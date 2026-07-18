// lib/services/transaction_service.dart
// Single source of truth for transaction CRUD + account balance coordination.
// All callers (TransactionScreen, voice processing, etc.) should use this service.
// Hive boxes are the source of truth. API calls are best-effort, non-blocking.

import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/account_model.dart';
import 'api_service.dart';

class TransactionService {
  static final _uuid = Uuid();

  /// Create a new transaction and update account balance atomically.
  /// Returns the created transaction, or null if failed.
  static Future<Transaction?> create({
    required String type,
    required String kategori,
    required double nominal,
    String? deskripsi,
    DateTime? timestamp,
    List<String>? tags,
    String? fromAccountId,
    String? toAccountId,
  }) async {
    final txBox = Hive.box<Transaction>('transactions');
    final accBox = Hive.box<Account>('accounts');

    // 1. Build transaction
    final transaction = Transaction(
      id: _uuid.v4(),
      type: type,
      kategori: kategori,
      nominal: nominal,
      deskripsi: deskripsi ?? '',
      timestamp: timestamp ?? DateTime.now(),
      tags: tags ?? [],
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
    );

    // 2. Save to Hive
    await txBox.add(transaction);

    // 3. Update account balance
    final balanceOk = await _applyBalance(accBox, transaction);

    // 4. If balance update failed, rollback transaction
    if (!balanceOk) {
      final key = _findKeyById(txBox, transaction.id);
      if (key != null) await txBox.delete(key);
      return null;
    }

    // 5. API call (best-effort, non-blocking)
    _sendToApi(transaction);

    return transaction;
  }

  /// Update an existing transaction. Reverses old balance, applies new.
  static Future<Transaction?> update({
    required String transactionId,
    required String type,
    required String kategori,
    required double nominal,
    String? deskripsi,
    DateTime? timestamp,
    List<String>? tags,
    String? fromAccountId,
    String? toAccountId,
  }) async {
    final txBox = Hive.box<Transaction>('transactions');
    final accBox = Hive.box<Account>('accounts');

    // 1. Find existing transaction
    final existingKey = _findKeyById(txBox, transactionId);
    if (existingKey == null) return null;
    final oldTx = txBox.get(existingKey);
    if (oldTx == null) return null;

    // 2. Build updated transaction
    final updatedTx = oldTx.copyWith(
      type: type,
      kategori: kategori,
      nominal: nominal,
      deskripsi: deskripsi,
      timestamp: timestamp,
      tags: tags,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
    );

    // 3. Reverse old balance
    await _reverseBalance(accBox, oldTx);

    // 4. Save updated transaction
    await txBox.put(existingKey, updatedTx);

    // 5. Apply new balance
    final balanceOk = await _applyBalance(accBox, updatedTx);

    // 6. If balance failed, restore old transaction and re-apply old balance
    if (!balanceOk) {
      await txBox.put(existingKey, oldTx);
      await _applyBalance(accBox, oldTx);
      return null;
    }

    return updatedTx;
  }

  /// Delete a transaction and restore account balance.
  static Future<bool> delete(String transactionId) async {
    final txBox = Hive.box<Transaction>('transactions');
    final accBox = Hive.box<Account>('accounts');

    // 1. Find transaction
    final key = _findKeyById(txBox, transactionId);
    if (key == null) return false;
    final tx = txBox.get(key);
    if (tx == null) return false;

    // 2. Reverse balance
    await _reverseBalance(accBox, tx);

    // 3. Delete from Hive
    await txBox.delete(key);

    return true;
  }

  // ─── Private helpers ───

  /// Apply transaction effect on account balance.
  /// Returns true if successful.
  static Future<bool> _applyBalance(
      Box<Account> accBox, Transaction tx) async {
    try {
      if (tx.type == 'pengeluaran' && tx.fromAccountId != null) {
        final key = _findAccountKey(accBox, tx.fromAccountId!);
        if (key == null) return false;
        final acc = accBox.get(key)!;
        final updated = acc.copyWith(
            saldoSaatIni: acc.saldoSaatIni - tx.nominal);
        await accBox.put(key, updated);
      } else if (tx.type == 'pemasukan' && tx.toAccountId != null) {
        final key = _findAccountKey(accBox, tx.toAccountId!);
        if (key == null) return false;
        final acc = accBox.get(key)!;
        final updated = acc.copyWith(
            saldoSaatIni: acc.saldoSaatIni + tx.nominal);
        await accBox.put(key, updated);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Reverse transaction effect on account balance.
  static Future<void> _reverseBalance(
      Box<Account> accBox, Transaction tx) async {
    if (tx.type == 'pengeluaran' && tx.fromAccountId != null) {
      final key = _findAccountKey(accBox, tx.fromAccountId!);
      if (key != null) {
        final acc = accBox.get(key)!;
        final updated = acc.copyWith(
            saldoSaatIni: acc.saldoSaatIni + tx.nominal);
        await accBox.put(key, updated);
      }
    } else if (tx.type == 'pemasukan' && tx.toAccountId != null) {
      final key = _findAccountKey(accBox, tx.toAccountId!);
      if (key != null) {
        final acc = accBox.get(key)!;
        final updated = acc.copyWith(
            saldoSaatIni: acc.saldoSaatIni - tx.nominal);
        await accBox.put(key, updated);
      }
    }
  }

  /// Find Hive key for an account by its id field.
  static dynamic _findAccountKey(Box<Account> box, String accountId) {
    for (final k in box.keys) {
      if (box.get(k)?.id == accountId) return k;
    }
    return null;
  }

  /// Find Hive key for a transaction by its id field.
  static dynamic _findKeyById(Box<Transaction> box, String id) {
    for (final k in box.keys) {
      if (box.get(k)?.id == id) return k;
    }
    return null;
  }

  /// Send transaction to API (best-effort, non-blocking).
  static void _sendToApi(Transaction tx) async {
    try {
      await ApiService.createTransaction({
        'id': tx.id,
        'type': tx.type,
        'kategori': tx.kategori,
        'nominal': tx.nominal,
        'deskripsi': tx.deskripsi,
        'timestamp': tx.timestamp.toIso8601String(),
        'fromAccountId': tx.fromAccountId,
        'toAccountId': tx.toAccountId,
        'tags': tx.tags,
      });
    } catch (_) {
      // API failure is non-critical
    }
  }
}
