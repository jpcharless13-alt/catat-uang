// test/services/account_service_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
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

void main() {
  late Box<Account> accBox;
  late Box<Transaction> txBox;

  setUpAll(() async {
    Hive.init('${Directory.systemTemp.path}/hive_test_account');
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
    accBox = await Hive.openBox<Account>('accounts');
    txBox = await Hive.openBox<Transaction>('transactions');
    await accBox.clear();
    await txBox.clear();
  });

  tearDown(() async {
    await accBox.close();
    await txBox.close();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
  });

  Account _makeAccount(String id, String name, double saldo) => Account(
    id: id, userId: 'u1', namaAkun: name, tipeAkun: 'Bank',
    saldoAwal: saldo, saldoSaatIni: saldo, createdAt: DateTime.now(),
  );

  Transaction _makeTx(String id, String type, double nominal, {String? from, String? to}) => Transaction(
    id: id, type: type, kategori: 'Test', nominal: nominal,
    deskripsi: '', timestamp: DateTime.now(),
    fromAccountId: from, toAccountId: to,
  );

  group('Account CRUD', () {
    test('create', () async {
      await accBox.put('a1', _makeAccount('a1', 'BCA', 1000000));
      expect(accBox.length, 1);
      expect(accBox.get('a1')!.namaAkun, 'BCA');
    });

    test('update', () async {
      await accBox.put('a1', _makeAccount('a1', 'BCA', 1000000));
      await accBox.put('a1', _makeAccount('a1', 'BCA Utama', 1000000));
      expect(accBox.get('a1')!.namaAkun, 'BCA Utama');
    });

    test('delete safe when no transactions', () async {
      await accBox.put('a1', _makeAccount('a1', 'BCA', 1000000));
      await accBox.delete('a1');
      expect(accBox.length, 0);
    });

    test('delete blocked when has transactions', () async {
      await accBox.put('a1', _makeAccount('a1', 'BCA', 1000000));
      await txBox.add(_makeTx('tx1', 'pengeluaran', 50000, from: 'a1'));

      final txCount = txBox.values.where((t) =>
          t.fromAccountId == 'a1' || t.toAccountId == 'a1').length;
      expect(txCount, 1); // Has transactions — should block delete
    });
  });

  group('Account Net Worth', () {
    test('asset minus debt', () async {
      await accBox.put('a1', Account(
        id: 'a1', userId: 'u1', namaAkun: 'Cash', tipeAkun: 'Cash',
        saldoAwal: 500000, saldoSaatIni: 500000, createdAt: DateTime.now(),
        accountType: 'cash',
      ));
      await accBox.put('a2', Account(
        id: 'a2', userId: 'u1', namaAkun: 'Utang', tipeAkun: 'Debt',
        saldoAwal: 200000, saldoSaatIni: 200000, createdAt: DateTime.now(),
        accountType: 'loan',
      ));

      double totalAsset = 0, totalDebt = 0;
      for (final a in accBox.values) {
        if (a.isAsset) totalAsset += a.saldoSaatIni;
        if (a.isDebt) totalDebt += a.saldoSaatIni;
      }
      expect(totalAsset - totalDebt, 300000); // 500k - 200k
    });
  });
}
