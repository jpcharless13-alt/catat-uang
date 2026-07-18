// test/services/transaction_service_test.dart
import 'dart:io';
// Unit tests for TransactionService — CRUD + balance coordination.
// Uses Hive temporary directory, no emulator needed.

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/models/category_model.dart';
import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/models/debt_loan_model.dart';
import 'package:catat_uang/models/recurring_transaction_model.dart';
import 'package:catat_uang/models/safe_balance_model.dart';
import 'package:catat_uang/models/tag_model.dart';
import 'package:catat_uang/models/persona_model.dart';
import 'package:catat_uang/models/book_model.dart';
import 'package:catat_uang/models/wishlist_model.dart';
import 'package:catat_uang/models/feedback_entry_model.dart';
import 'package:catat_uang/models/goal_record_model.dart';
import 'package:catat_uang/services/transaction_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Box<Transaction> txBox;
  late Box<Account> accBox;

  setUpAll(() async {
    // Use temp directory for Hive
    Hive.init('${Directory.systemTemp.path}/hive_test_tx_service');
    
    // Register adapters
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(BudgetAdapter());
    Hive.registerAdapter(FinancialGoalAdapter());
    Hive.registerAdapter(DebtLoanAdapter());
    Hive.registerAdapter(RecurringTransactionAdapter());
    Hive.registerAdapter(SaldoAmanConfigAdapter());
    Hive.registerAdapter(TagAdapter());
    Hive.registerAdapter(UserPersonaAdapter());
    Hive.registerAdapter(AccountBookAdapter());
    Hive.registerAdapter(WishlistAdapter());
    Hive.registerAdapter(GoalRecordAdapter());
  });

  setUp(() async {
    txBox = await Hive.openBox<Transaction>('transactions');
    accBox = await Hive.openBox<Account>('accounts');
    
    // Clear boxes
    await txBox.clear();
    await accBox.clear();
    
    // Create test account with Rp 1.000.000
    await accBox.put('acc-1', Account(
      id: 'acc-1',
      userId: 'user-1',
      namaAkun: 'BCA Test',
      tipeAkun: 'Bank',
      saldoAwal: 1000000,
      saldoSaatIni: 1000000,
      createdAt: DateTime.now(),
      isActive: true,
    ));
  });

  tearDown(() async {
    await txBox.close();
    await accBox.close();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
  });

  group('TransactionService.create', () {
    test('pengeluaran decreases account balance', () async {
      final tx = await TransactionService.create(
        type: 'pengeluaran',
        kategori: 'Makanan',
        nominal: 12345,
        fromAccountId: 'acc-1',
      );
      
      expect(tx, isNotNull);
      expect(tx!.nominal, 12345);
      expect(tx.type, 'pengeluaran');
      
      // Check Hive
      expect(txBox.length, 1);
      
      // Check balance
      final acc = accBox.get('acc-1');
      expect(acc!.saldoSaatIni, 1000000 - 12345); // Rp 987.655
    });

    test('pemasukan increases account balance', () async {
      final tx = await TransactionService.create(
        type: 'pemasukan',
        kategori: 'Gaji',
        nominal: 100000,
        toAccountId: 'acc-1',
      );
      
      expect(tx, isNotNull);
      
      final acc = accBox.get('acc-1');
      expect(acc!.saldoSaatIni, 1000000 + 100000); // Rp 1.100.000
    });

    test('transaction saved with correct fields', () async {
      final tx = await TransactionService.create(
        type: 'pengeluaran',
        kategori: 'Transport',
        nominal: 5000,
        deskripsi: 'Bensin',
        fromAccountId: 'acc-1',
      );
      
      expect(tx!.kategori, 'Transport');
      expect(tx.deskripsi, 'Bensin');
      expect(tx.fromAccountId, 'acc-1');
      expect(tx.id, isNotEmpty);
    });
  });

  group('TransactionService.update', () {
    test('edit reverses old balance and applies new', () async {
      // Create: pengeluaran 10000
      final tx = await TransactionService.create(
        type: 'pengeluaran',
        kategori: 'Makanan',
        nominal: 10000,
        fromAccountId: 'acc-1',
      );
      
      expect(accBox.get('acc-1')!.saldoSaatIni, 990000);
      
      // Edit to 20000
      final updated = await TransactionService.update(
        transactionId: tx!.id,
        type: 'pengeluaran',
        kategori: 'Makanan',
        nominal: 20000,
        fromAccountId: 'acc-1',
      );
      
      expect(updated, isNotNull);
      expect(updated!.nominal, 20000);
      
      // Balance: 1000000 - 10000 (reverse) - 20000 (new) = 980000
      // Wait — reverse gives back 10000, then new takes 20000
      // So: 990000 + 10000 - 20000 = 980000
      expect(accBox.get('acc-1')!.saldoSaatIni, 980000);
    });

    test('edit preserves transaction count', () async {
      final tx = await TransactionService.create(
        type: 'pengeluaran',
        kategori: 'Makanan',
        nominal: 10000,
        fromAccountId: 'acc-1',
      );
      
      await TransactionService.update(
        transactionId: tx!.id,
        type: 'pengeluaran',
        kategori: 'Makanan',
        nominal: 20000,
        fromAccountId: 'acc-1',
      );
      
      expect(txBox.length, 1); // Still 1 transaction
    });
  });

  group('TransactionService.delete', () {
    test('delete restores account balance', () async {
      // Create: pengeluaran 12345
      final tx = await TransactionService.create(
        type: 'pengeluaran',
        kategori: 'Makanan',
        nominal: 12345,
        fromAccountId: 'acc-1',
      );
      
      expect(accBox.get('acc-1')!.saldoSaatIni, 987655);
      
      // Delete
      final ok = await TransactionService.delete(tx!.id);
      
      expect(ok, true);
      expect(txBox.length, 0);
      expect(accBox.get('acc-1')!.saldoSaatIni, 1000000); // Restored
    });

    test('delete returns false for non-existent', () async {
      final ok = await TransactionService.delete('non-existent-id');
      expect(ok, false);
    });
  });

  group('TransactionService — full CRUD cycle', () {
    test('create → edit → delete restores original balance', () async {
      // Initial balance: 1.000.000
      expect(accBox.get('acc-1')!.saldoSaatIni, 1000000);
      
      // Create pengeluaran 12345
      final tx = await TransactionService.create(
        type: 'pengeluaran',
        kategori: 'Test',
        nominal: 12345,
        fromAccountId: 'acc-1',
      );
      expect(accBox.get('acc-1')!.saldoSaatIni, 987655);
      
      // Edit to 20000
      await TransactionService.update(
        transactionId: tx!.id,
        type: 'pengeluaran',
        kategori: 'Test',
        nominal: 20000,
        fromAccountId: 'acc-1',
      );
      expect(accBox.get('acc-1')!.saldoSaatIni, 980000);
      
      // Delete
      await TransactionService.delete(tx.id);
      expect(accBox.get('acc-1')!.saldoSaatIni, 1000000);
      expect(txBox.length, 0);
    });
  });
}

// Need to import dart:io for Directory
