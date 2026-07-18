// test/services/budget_service_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/models/category_model.dart';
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
  late Box<Budget> budgetBox;
  late Box<Transaction> txBox;

  setUpAll(() async {
    Hive.init('${Directory.systemTemp.path}/hive_test_budget');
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
    budgetBox = await Hive.openBox<Budget>('budgets');
    txBox = await Hive.openBox<Transaction>('transactions');
    await budgetBox.clear();
    await txBox.clear();
  });

  tearDown(() async {
    await budgetBox.close();
    await txBox.close();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
  });

  Budget _makeBudget(String id, String kategori, double anggaran) => Budget(
    id: id, kategori: kategori, totalAnggaran: anggaran,
    periode: 'bulanan', tanggalMulai: DateTime.now(), userId: 'u1',
  );

  group('Budget CRUD', () {
    test('create', () async {
      await budgetBox.put('b1', _makeBudget('b1', 'Makanan', 500000));
      expect(budgetBox.length, 1);
      expect(budgetBox.get('b1')!.totalAnggaran, 500000);
    });

    test('update', () async {
      await budgetBox.put('b1', _makeBudget('b1', 'Makanan', 500000));
      await budgetBox.put('b1', _makeBudget('b1', 'Makanan', 750000));
      expect(budgetBox.get('b1')!.totalAnggaran, 750000);
    });

    test('delete', () async {
      await budgetBox.put('b1', _makeBudget('b1', 'Makanan', 500000));
      await budgetBox.delete('b1');
      expect(budgetBox.length, 0);
    });
  });

  group('Budget progress calculation', () {
    test('under 100%', () async {
      await budgetBox.put('b1', _makeBudget('b1', 'Makanan', 500000));
      // Simulate spending 200k on Makanan
      await txBox.add(Transaction(
        id: 'tx1', type: 'pengeluaran', kategori: 'Makanan',
        nominal: 200000, deskripsi: '', timestamp: DateTime.now(),
      ));

      final budget = budgetBox.get('b1')!;
      final spent = txBox.values
          .where((t) => t.type == 'pengeluaran' && t.kategori == budget.kategori)
          .fold<double>(0, (sum, t) => sum + t.nominal);
      final progress = spent / budget.totalAnggaran;

      expect(spent, 200000);
      expect(progress, 0.4); // 40%
    });

    test('over 100%', () async {
      await budgetBox.put('b1', _makeBudget('b1', 'Makanan', 500000));
      await txBox.add(Transaction(
        id: 'tx1', type: 'pengeluaran', kategori: 'Makanan',
        nominal: 600000, deskripsi: '', timestamp: DateTime.now(),
      ));

      final spent = txBox.values
          .where((t) => t.type == 'pengeluaran' && t.kategori == 'Makanan')
          .fold<double>(0, (sum, t) => sum + t.nominal);

      expect(spent > 500000, true); // Over budget
    });

    test('exactly 100%', () async {
      await budgetBox.put('b1', _makeBudget('b1', 'Transport', 300000));
      await txBox.add(Transaction(
        id: 'tx1', type: 'pengeluaran', kategori: 'Transport',
        nominal: 300000, deskripsi: '', timestamp: DateTime.now(),
      ));

      final spent = txBox.values
          .where((t) => t.type == 'pengeluaran' && t.kategori == 'Transport')
          .fold<double>(0, (sum, t) => sum + t.nominal);
      final progress = spent / 300000;

      expect(progress, 1.0); // Exactly 100%
    });
  });
}
