// test/services/category_service_test.dart
// Unit tests for Category CRUD + archive + filter by type.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:catat_uang/models/category_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/account_model.dart';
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
  late Box<Category> catBox;

  setUpAll(() async {
    Hive.init('${Directory.systemTemp.path}/hive_test_category');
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
    catBox = await Hive.openBox<Category>('categories');
    await catBox.clear();
  });

  tearDown(() async {
    await catBox.close();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
  });

  group('Category CRUD', () {
    test('create category', () async {
      final cat = Category(
        id: 'cat-1', userId: 'u1', namaKategori: 'Makanan',
        tipeDefault: 'pengeluaran', ikon: 'fastfood',
      );
      await catBox.put(cat.id, cat);

      expect(catBox.length, 1);
      expect(catBox.get('cat-1')!.namaKategori, 'Makanan');
    });

    test('update category', () async {
      final cat = Category(
        id: 'cat-1', userId: 'u1', namaKategori: 'Makanan',
        tipeDefault: 'pengeluaran',
      );
      await catBox.put(cat.id, cat);

      final updated = cat.copyWith(namaKategori: 'Makanan & Minuman');
      await catBox.put(cat.id, updated);

      expect(catBox.length, 1);
      expect(catBox.get('cat-1')!.namaKategori, 'Makanan & Minuman');
    });

    test('archive (soft delete)', () async {
      final cat = Category(
        id: 'cat-1', userId: 'u1', namaKategori: 'Makanan',
        tipeDefault: 'pengeluaran',
      );
      await catBox.put(cat.id, cat);

      // Archive
      final archived = cat.copyWith(isArchived: true);
      await catBox.put(cat.id, archived);

      // Still in box
      expect(catBox.length, 1);
      expect(catBox.get('cat-1')!.isArchived, true);

      // Filtered out when querying active
      final active = catBox.values.where((c) => !c.isArchived).toList();
      expect(active.length, 0);
    });
  });

  group('Category filter by type', () {
    setUp(() async {
      await catBox.put('c1', Category(
        id: 'c1', userId: 'u1', namaKategori: 'Gaji',
        tipeDefault: 'pemasukan',
      ));
      await catBox.put('c2', Category(
        id: 'c2', userId: 'u1', namaKategori: 'Makanan',
        tipeDefault: 'pengeluaran',
      ));
      await catBox.put('c3', Category(
        id: 'c3', userId: 'u1', namaKategori: 'Bonus',
        tipeDefault: 'pemasukan',
      ));
      await catBox.put('c4', Category(
        id: 'c4', userId: 'u1', namaKategori: 'Transport',
        tipeDefault: 'pengeluaran',
      ));
    });

    test('filter pemasukan returns only pemasukan', () {
      final result = catBox.values
          .where((c) => c.tipeDefault == 'pemasukan')
          .toList();
      expect(result.length, 2);
      expect(result.every((c) => c.tipeDefault == 'pemasukan'), true);
    });

    test('filter pengeluaran returns only pengeluaran', () {
      final result = catBox.values
          .where((c) => c.tipeDefault == 'pengeluaran')
          .toList();
      expect(result.length, 2);
      expect(result.every((c) => c.tipeDefault == 'pengeluaran'), true);
    });

    test('filter excludes archived', () {
      // Archive Makanan
      final makanan = catBox.get('c2')!;
      catBox.put('c2', makanan.copyWith(isArchived: true));

      final result = catBox.values
          .where((c) => !c.isArchived && c.tipeDefault == 'pengeluaran')
          .toList();
      expect(result.length, 1);
      expect(result[0].namaKategori, 'Transport');
    });

    test('total count includes archived', () {
      final makanan = catBox.get('c2')!;
      catBox.put('c2', makanan.copyWith(isArchived: true));

      expect(catBox.length, 4); // All still in box
      final active = catBox.values.where((c) => !c.isArchived).toList();
      expect(active.length, 3); // 1 archived
    });
  });
}
