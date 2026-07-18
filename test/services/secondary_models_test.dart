// test/services/secondary_models_test.dart
// Unit tests for secondary module models: CRUD + basic operations.
import 'dart:io';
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

void main() {
  setUpAll(() async {
    Hive.init('${Directory.systemTemp.path}/hive_test_secondary');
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

  tearDownAll(() async {
    await Hive.deleteFromDisk();
  });

  group('FinancialGoal CRUD', () {
    late Box<FinancialGoal> box;
    setUp(() async { box = await Hive.openBox<FinancialGoal>('goals'); await box.clear(); });
    tearDown(() async { await box.close(); });

    test('create + read', () async {
      final goal = FinancialGoal(
        id: 'g1', namaTujuan: 'Liburan', targetNominal: 5000000,
        danaTerkumpul: 0, targetTanggal: DateTime.now().add(Duration(days: 365)),
      );
      await box.put(goal.id, goal);
      expect(box.length, 1);
      expect(box.get('g1')!.namaTujuan, 'Liburan');
    });

    test('update progress', () async {
      final goal = FinancialGoal(
        id: 'g1', namaTujuan: 'Liburan', targetNominal: 5000000,
        danaTerkumpul: 0, targetTanggal: DateTime.now().add(Duration(days: 365)),
      );
      await box.put(goal.id, goal);
      final updated = goal.copyWith(danaTerkumpul: 2500000);
      await box.put(goal.id, updated);
      expect(box.get('g1')!.danaTerkumpul, 2500000);
      expect(box.get('g1')!.danaTerkumpul, 2500000);
    });

    test('delete', () async {
      await box.put('g1', FinancialGoal(
        id: 'g1', namaTujuan: 'Liburan', targetNominal: 5000000,
        danaTerkumpul: 0, targetTanggal: DateTime.now(),
      ));
      await box.delete('g1');
      expect(box.length, 0);
    });
  });

  group('Wishlist CRUD', () {
    late Box<Wishlist> box;
    setUp(() async { box = await Hive.openBox<Wishlist>('wishlists'); await box.clear(); });
    tearDown(() async { await box.close(); });

    test('create + read', () async {
      final w = Wishlist(
        id: 'w1', userId: 'u1', nama: 'Laptop Baru',
        targetHarga: 10000000, status: 'active', updatedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );
      await box.put(w.id, w);
      expect(box.length, 1);
      expect(box.get('w1')!.nama, 'Laptop Baru');
    });

    test('mark as bought', () async {
      final w = Wishlist(
        id: 'w1', userId: 'u1', nama: 'Laptop',
        targetHarga: 10000000, status: 'active', updatedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );
      await box.put(w.id, w);
      await box.put(w.id, w.copyWith(status: 'bought'));
      expect(box.get('w1')!.status, 'bought');
    });

    test('delete', () async {
      await box.put('w1', Wishlist(
        id: 'w1', userId: 'u1', nama: 'Laptop',
        targetHarga: 10000000, status: 'active', updatedAt: DateTime.now(), createdAt: DateTime.now(),
      ));
      await box.delete('w1');
      expect(box.length, 0);
    });
  });

  group('DebtLoan CRUD', () {
    late Box<DebtLoan> box;
    setUp(() async { box = await Hive.openBox<DebtLoan>('debt_loans'); await box.clear(); });
    tearDown(() async { await box.close(); });

    test('create debt', () async {
      final dl = DebtLoan(
        id: 'dl1', userId: 'u1', namaPihak: 'Bank BCA',
        tipe: 'utang', jumlahPokok: 10000000,
        jumlahTerbayar: 0, tanggalMulai: DateTime.now(),
      );
      await box.put(dl.id, dl);
      expect(box.length, 1);
      expect(box.get('dl1')!.tipe, 'utang');
    });

    test('update payment', () async {
      final dl = DebtLoan(
        id: 'dl1', userId: 'u1', namaPihak: 'Bank',
        tipe: 'utang', jumlahPokok: 10000000,
        jumlahTerbayar: 0, tanggalMulai: DateTime.now(),
      );
      await box.put(dl.id, dl);
      await box.put(dl.id, dl.copyWith(jumlahTerbayar: 5000000));
      expect(box.get('dl1')!.jumlahTerbayar, 5000000);
    });

    test('delete', () async {
      await box.put('dl1', DebtLoan(
        id: 'dl1', userId: 'u1', namaPihak: 'Bank',
        tipe: 'utang', jumlahPokok: 10000000,
        jumlahTerbayar: 0, tanggalMulai: DateTime.now(),
      ));
      await box.delete('dl1');
      expect(box.length, 0);
    });
  });

  group('AccountBook CRUD', () {
    late Box<AccountBook> box;
    setUp(() async { box = await Hive.openBox<AccountBook>('account_books'); await box.clear(); });
    tearDown(() async { await box.close(); });

    test('create + read', () async {
      final book = AccountBook(
        id: 'b1', userId: 'u1', nama: 'Buku Utama',
        icon: 'book', isDefault: true, createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      await box.put(book.id, book);
      expect(box.length, 1);
      expect(box.get('b1')!.nama, 'Buku Utama');
    });

    test('delete', () async {
      await box.put('b1', AccountBook(
        id: 'b1', userId: 'u1', nama: 'Test',
        icon: 'book', isDefault: false, createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ));
      await box.delete('b1');
      expect(box.length, 0);
    });
  });

  group('Tag CRUD', () {
    late Box<Tag> box;
    setUp(() async { box = await Hive.openBox<Tag>('tags'); await box.clear(); });
    tearDown(() async { await box.close(); });

    test('create + read', () async {
      final tag = Tag(
        id: 't1', userId: 'u1', nama: 'Penting',
        createdAt: DateTime.now(),
      );
      await box.put(tag.id, tag);
      expect(box.length, 1);
      expect(box.get('t1')!.nama, 'Penting');
    });

    test('delete', () async {
      await box.put('t1', Tag(
        id: 't1', userId: 'u1', nama: 'Test',
        createdAt: DateTime.now(),
      ));
      await box.delete('t1');
      expect(box.length, 0);
    });
  });
}
