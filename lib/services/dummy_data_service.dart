// lib/services/dummy_data_service.dart
// Generate realistic dummy data for testing — Gen Z entrepreneur persona

import 'dart:math';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/models/category_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/models/goal_record_model.dart';
import 'package:catat_uang/models/safe_balance_model.dart';
import 'package:catat_uang/models/wishlist_model.dart';

class DummyDataService {
  static final _rng = Random();
  static const _uuid = Uuid();
  static const _userId = 'default_user';

  /// Generate all dummy data. Returns summary string.
  /// Clears old dummy data first (identified by ID prefix 'dummy-').
  static Future<String> generate() async {
    // Clear old dummy data first
    await clearDummyData();

    final accounts = _generateAccounts();
    final categories = _generateCategories();
    final transactions = _generateTransactions(accounts, categories);
    final budgets = _generateBudgets();
    final goals = _generateGoals();
    final goalRecords = _generateGoalRecords(goals);
    final saldoAman = _generateSaldoAman();
    final wishlists = _generateWishlists();

    // Write to Hive
    final accountsBox = Hive.box<Account>('accounts');
    for (final a in accounts) {
      await accountsBox.put(a.id, a);
    }

    final categoriesBox = Hive.box<Category>('categories');
    for (final c in categories) {
      await categoriesBox.put(c.id, c);
    }

    final transactionsBox = Hive.box<Transaction>('transactions');
    for (final t in transactions) {
      await transactionsBox.put(t.id, t);
    }

    final budgetsBox = Hive.box<Budget>('budgets');
    for (final b in budgets) {
      await budgetsBox.put(b.id, b);
    }

    final goalsBox = Hive.box<FinancialGoal>('goals');
    for (final g in goals) {
      await goalsBox.put(g.id, g);
    }

    final goalRecordsBox = Hive.box<GoalRecord>('goal_records');
    for (final gr in goalRecords) {
      await goalRecordsBox.put(gr.id, gr);
    }

    final saldoBox = Hive.box<SaldoAmanConfig>('saldo_aman');
    await saldoBox.put('default_config', saldoAman);

    final wishlistsBox = Hive.box<Wishlist>('wishlists');
    for (final w in wishlists) {
      await wishlistsBox.put(w.id, w);
    }

    // Set persona
    final settingsBox = Hive.box('settings');
    await settingsBox.put('user_persona_confirmed', 'genz');
    await settingsBox.put('hasCompletedOnboarding', true);

    return '✅ Dummy data generated!\n'
        '• ${accounts.length} akun\n'
        '• ${categories.length} kategori\n'
        '• ${transactions.length} transaksi (7 hari)\n'
        '• ${budgets.length} budget\n'
        '• ${goals.length} saving goals\n'
        '• ${goalRecords.length} goal records\n'
        '• Saldo Aman + ${saldoAman.tagihanWajib.length} tagihan\n'
        '• ${wishlists.length} wishlist';
  }

  // ─── Accounts ───
  static List<Account> _generateAccounts() {
    final now = DateTime.now();
    return [
      Account(
        id: _uuid.v4(),
        userId: _userId,
        namaAkun: 'Kas Toko',
        tipeAkun: 'Cash',
        saldoAwal: 3500000,
        saldoSaatIni: 3500000,
        createdAt: now.subtract(const Duration(days: 90)),
        accountType: 'cash',
        icon: 'store',
      ),
      Account(
        id: _uuid.v4(),
        userId: _userId,
        namaAkun: 'BCA',
        tipeAkun: 'Bank',
        saldoAwal: 8000000,
        saldoSaatIni: 8000000,
        createdAt: now.subtract(const Duration(days: 90)),
        accountType: 'virtual',
        icon: 'account_balance',
      ),
      Account(
        id: _uuid.v4(),
        userId: _userId,
        namaAkun: 'GoPay',
        tipeAkun: 'E-Wallet',
        saldoAwal: 500000,
        saldoSaatIni: 500000,
        createdAt: now.subtract(const Duration(days: 60)),
        accountType: 'virtual',
        icon: 'account_balance_wallet',
      ),
      Account(
        id: _uuid.v4(),
        userId: _userId,
        namaAkun: 'Cash Dompet',
        tipeAkun: 'Cash',
        saldoAwal: 200000,
        saldoSaatIni: 200000,
        createdAt: now.subtract(const Duration(days: 90)),
        accountType: 'cash',
        icon: 'wallet',
      ),
    ];
  }

  // ─── Categories ───
  static List<Category> _generateCategories() {
    final expenseCategories = [
      ('Makanan & Minuman', 'restaurant'),
      ('Transportasi', 'directions_car'),
      ('Nongkrong', 'local_cafe'),
      ('Belanja', 'shopping_bag'),
      ('Tagihan', 'receipt_long'),
      ('Hiburan', 'movie'),
      ('Kesehatan', 'health_and_safety'),
      ('Donasi', 'volunteer_activism'),
    ];
    final incomeCategories = [
      ('Omzet/Penjualan', 'trending_up'),
      ('Gaji', 'payments'),
      ('Freelance', 'laptop_mac'),
      ('Bonus', 'card_giftcard'),
    ];

    final list = <Category>[];
    for (final (name, icon) in expenseCategories) {
      list.add(Category(
        id: _uuid.v4(),
        userId: _userId,
        namaKategori: name,
        tipeDefault: 'pengeluaran',
        ikon: icon,
        isUserDefined: false,
      ));
    }
    for (final (name, icon) in incomeCategories) {
      list.add(Category(
        id: _uuid.v4(),
        userId: _userId,
        namaKategori: name,
        tipeDefault: 'pemasukan',
        ikon: icon,
        isUserDefined: false,
      ));
    }
    return list;
  }

  // ─── Transactions (7 days, 4-10 per day, realistic Gen Z pattern) ───
  static List<Transaction> _generateTransactions(
    List<Account> accounts,
    List<Category> categories,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDate = today.subtract(const Duration(days: 7));
    final transactions = <Transaction>[];

    // Build category lookup
    final catMap = <String, String>{};
    for (final c in categories) {
      catMap[c.namaKategori] = c.id;
    }

    // Account IDs for rotation
    final cashDompetId = accounts.firstWhere((a) => a.namaAkun == 'Cash Dompet').id;
    final bcaId = accounts.firstWhere((a) => a.namaAkun == 'BCA').id;
    final gopayId = accounts.firstWhere((a) => a.namaAkun == 'GoPay').id;
    final kasTokoId = accounts.firstWhere((a) => a.namaAkun == 'Kas Toko').id;
    final expenseAccounts = [cashDompetId, gopayId, bcaId];

    for (int d = 0; d < 7; d++) {
      final date = startDate.add(Duration(days: d));
      final weekday = date.weekday; // 1=Mon, 7=Sun
      final isWeekend = weekday >= 6;
      final dayOfMonth = date.day;

      // ── Morning: Kopi (setiap hari, 70% chance) ──
      if (_rng.nextDouble() < 0.70) {
        transactions.add(_exp(
          kategori: 'Makanan & Minuman',
          nominal: _randRange(15000, 25000),
          deskripsi: _pick(['Kopi pagi', 'Kopi susu', 'Es kopi', 'Kopi kekinian']),
          ts: DateTime(date.year, date.month, date.day, _rng.nextInt(2) + 7, _rng.nextInt(60)),
          accountId: _pick(expenseAccounts),
          tags: ['#kopipagi'],
        ));
      }

      // ── Siang: Makan siang (weekdays 90%, weekend 60%) ──
      if ((_rng.nextDouble() < (isWeekend ? 0.60 : 0.90))) {
        transactions.add(_exp(
          kategori: 'Makanan & Minuman',
          nominal: _randRange(20000, 35000),
          deskripsi: _pick(['Makan siang', 'Nasi padang', 'Mie ayam', 'Soto', 'Nasi goreng']),
          ts: DateTime(date.year, date.month, date.day, _rng.nextInt(2) + 12, _rng.nextInt(60)),
          accountId: _pick(expenseAccounts),
        ));
      }

      // ── Transportasi (weekdays 80%) ──
      if (!isWeekend && _rng.nextDouble() < 0.80) {
        transactions.add(_exp(
          kategori: 'Transportasi',
          nominal: _randRange(10000, 20000),
          deskripsi: _pick(['Ojol ke kampus', 'Grab', 'Gojek', 'Bensin']),
          ts: DateTime(date.year, date.month, date.day, _rng.nextInt(2) + 8, _rng.nextInt(60)),
          accountId: gopayId,
          tags: ['#transport'],
        ));
      }

      // ── Nongkrong (3x seminggu, ~43% chance per day) ──
      if (_rng.nextDouble() < 0.43) {
        transactions.add(_exp(
          kategori: 'Nongkrong',
          nominal: _randRange(25000, 50000),
          deskripsi: _pick(['Nongkrong cafe', 'Ngopi sore', 'Meet client', 'Karaoke']),
          ts: DateTime(date.year, date.month, date.day, _rng.nextInt(2) + 16, _rng.nextInt(60)),
          accountId: _pick(expenseAccounts),
          tags: ['#nongkrong'],
        ));
      }

      // ── Omzet/Penjualan (3-4x seminggu, ~50% chance) ──
      if (_rng.nextDouble() < 0.50) {
        transactions.add(_inc(
          kategori: 'Omzet/Penjualan',
          nominal: _randRange(100000, 300000),
          deskripsi: _pick(['Jualan online', 'Order GoFood', 'Penjualan toko', 'Reseller payout']),
          ts: DateTime(date.year, date.month, date.day, _rng.nextInt(3) + 14, _rng.nextInt(60)),
          accountId: kasTokoId,
          tags: ['#client'],
        ));
      }

      // ── Weekend: Hiburan (1x seminggu) ──
      if (isWeekend && _rng.nextDouble() < 0.50) {
        transactions.add(_exp(
          kategori: 'Hiburan',
          nominal: _randRange(50000, 100000),
          deskripsi: _pick(['Nonton bioskop', 'Netflix', 'Spotify', 'Main game']),
          ts: DateTime(date.year, date.month, date.day, _rng.nextInt(3) + 19, _rng.nextInt(60)),
          accountId: _pick(expenseAccounts),
        ));
      }

      // ── Random extra expense (20% chance) ──
      if (_rng.nextDouble() < 0.20) {
        final extraCat = _pick(['Belanja', 'Kesehatan', 'Donasi']);
        transactions.add(_exp(
          kategori: extraCat,
          nominal: _randRange(15000, 80000),
          deskripsi: extraCat == 'Belanja'
              ? _pick(['Shopee', 'Tokopedia', 'Beli baju'])
              : extraCat == 'Kesehatan'
                  ? _pick(['Beli obat', 'Vitamin', 'Masker'])
                  : _pick(['Sedekah', 'Infaq']),
          ts: DateTime(date.year, date.month, date.day, _rng.nextInt(3) + 10, _rng.nextInt(60)),
          accountId: _pick(expenseAccounts),
          tags: ['#jajanonline'],
        ));
      }
    }

    // ── Gaji tanggal 25 ──
    final gajiDate = DateTime(now.year, now.month, 25);
    if (gajiDate.isAfter(startDate) && gajiDate.isBefore(today.add(const Duration(days: 1)))) {
      transactions.add(_inc(
        kategori: 'Gaji',
        nominal: 5000000,
        deskripsi: 'Gaji bulanan',
        ts: DateTime(gajiDate.year, gajiDate.month, gajiDate.day, 10, 0),
        accountId: bcaId,
      ));
    }

    // ── Freelance income (2-3x per month) ──
    for (int i = 0; i < 3; i++) {
      final day = _rng.nextInt(28) + 1;
      final fDate = DateTime(now.year, now.month, day);
      if (fDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
          fDate.isBefore(today.add(const Duration(days: 1)))) {
        transactions.add(_inc(
          kategori: 'Freelance',
          nominal: _randRange(300000, 800000),
          deskripsi: _pick(['Desain logo', 'Web development', 'Content creator']),
          ts: DateTime(fDate.year, fDate.month, fDate.day, 15, _rng.nextInt(60)),
          accountId: bcaId,
          tags: ['#client'],
        ));
      }
    }

    // ── Tagihan: Sewa kos ──
    final sewaDate = DateTime(now.year, now.month, 20);
    if (sewaDate.isAfter(startDate) && sewaDate.isBefore(today.add(const Duration(days: 1)))) {
      transactions.add(_exp(
        kategori: 'Tagihan',
        nominal: 500000,
        deskripsi: 'Sewa kos bulan ini',
        ts: DateTime(sewaDate.year, sewaDate.month, sewaDate.day, 9, 0),
        accountId: bcaId,
      ));
    }

    // ── Tagihan: Listrik ──
    final listrikDate = DateTime(now.year, now.month, 25);
    if (listrikDate.isAfter(startDate) && listrikDate.isBefore(today.add(const Duration(days: 1)))) {
      transactions.add(_exp(
        kategori: 'Tagihan',
        nominal: 150000,
        deskripsi: 'Bayar listrik',
        ts: DateTime(listrikDate.year, listrikDate.month, listrikDate.day, 10, 30),
        accountId: gopayId,
      ));
    }

    // ── Tagihan: Internet ──
    final inetDate = DateTime(now.year, now.month, 28);
    if (inetDate.isAfter(startDate) && inetDate.isBefore(today.add(const Duration(days: 1)))) {
      transactions.add(_exp(
        kategori: 'Tagihan',
        nominal: 100000,
        deskripsi: 'Bayar internet',
        ts: DateTime(inetDate.year, inetDate.month, inetDate.day, 11, 0),
        accountId: gopayId,
      ));
    }

    // Sort by timestamp descending
    transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return transactions;
  }

  // ─── Budgets ───
  static List<Budget> _generateBudgets() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    return [
      Budget(
        id: _uuid.v4(),
        kategori: 'Makanan & Minuman',
        totalAnggaran: 1000000,
        periode: 'Bulanan',
        tanggalMulai: monthStart,
        userId: _userId,
        periodType: 'monthly',
        notificationEnabled: true,
      ),
      Budget(
        id: _uuid.v4(),
        kategori: 'Nongkrong',
        totalAnggaran: 500000,
        periode: 'Bulanan',
        tanggalMulai: monthStart,
        userId: _userId,
        periodType: 'monthly',
        notificationEnabled: true,
      ),
      Budget(
        id: _uuid.v4(),
        kategori: 'Transportasi',
        totalAnggaran: 300000,
        periode: 'Bulanan',
        tanggalMulai: monthStart,
        userId: _userId,
        periodType: 'monthly',
        notificationEnabled: true,
      ),
    ];
  }

  // ─── Financial Goals ───
  static List<FinancialGoal> _generateGoals() {
    final now = DateTime.now();
    return [
      FinancialGoal(
        id: 'goal_motor_001',
        namaTujuan: 'Beli Motor',
        targetNominal: 3000000,
        danaTerkumpul: 1350000,
        targetTanggal: DateTime(now.year + 1, now.month, 1),
        deskripsiTujuan: 'Tabungan buat beli motor Honda Beat',
        prioritas: 1,
        displayHome: true,
      ),
      FinancialGoal(
        id: 'goal_bali_002',
        namaTujuan: 'Liburan Bali',
        targetNominal: 2000000,
        danaTerkumpul: 400000,
        targetTanggal: DateTime(now.year, now.month + 3, 15),
        deskripsiTujuan: 'Liburan ke Bali bareng teman',
        prioritas: 2,
        displayHome: true,
      ),
    ];
  }

  // ─── Goal Records ───
  static List<GoalRecord> _generateGoalRecords(List<FinancialGoal> goals) {
    final now = DateTime.now();
    final records = <GoalRecord>[];

    // Motor: 5 deposits over past months
    for (int i = 0; i < 5; i++) {
      records.add(GoalRecord(
        id: _uuid.v4(),
        userId: _userId,
        goalId: 'goal_motor_001',
        nominal: _randRange(200000, 350000),
        catatan: _pick(['Tabungan bulanan', 'Sisa jualan', 'Nabung motor']),
        createdAt: now.subtract(Duration(days: (i + 1) * 15)),
      ));
    }

    // Bali: 2 deposits
    for (int i = 0; i < 2; i++) {
      records.add(GoalRecord(
        id: _uuid.v4(),
        userId: _userId,
        goalId: 'goal_bali_002',
        nominal: _randRange(150000, 250000),
        catatan: _pick(['Nabung liburan', 'Sisa freelance']),
        createdAt: now.subtract(Duration(days: (i + 1) * 20)),
      ));
    }

    return records;
  }

  // ─── Saldo Aman Config ───
  static SaldoAmanConfig _generateSaldoAman() {
    final now = DateTime.now();
    return SaldoAmanConfig(
      id: 'saldo_aman_default',
      tanggalMasukUang: DateTime(now.year, now.month, 25),
      targetTabungan: 500000,
      tagihanWajib: [
        Tagihan(
          id: _uuid.v4(),
          nama: 'Sewa Kos',
          nominal: 500000,
          tanggalJatuhTempo: DateTime(now.year, now.month, 20),
          sudahDibayar: now.day > 20,
        ),
        Tagihan(
          id: _uuid.v4(),
          nama: 'Listrik',
          nominal: 150000,
          tanggalJatuhTempo: DateTime(now.year, now.month, 25),
          sudahDibayar: now.day > 25,
        ),
        Tagihan(
          id: _uuid.v4(),
          nama: 'Internet',
          nominal: 100000,
          tanggalJatuhTempo: DateTime(now.year, now.month, 28),
          sudahDibayar: now.day > 28,
        ),
      ],
      isActive: true,
    );
  }

  // ─── Wishlists ───
  static List<Wishlist> _generateWishlists() {
    final now = DateTime.now();
    return [
      Wishlist(
        id: _uuid.v4(),
        userId: _userId,
        nama: 'AirPods Pro',
        targetHarga: 3000000,
        deskripsi: 'AirPods Pro 2nd gen',
        status: 'wanted',
        createdAt: now.subtract(const Duration(days: 14)),
        updatedAt: now.subtract(const Duration(days: 14)),
      ),
      Wishlist(
        id: _uuid.v4(),
        userId: _userId,
        nama: 'Nike Air Force',
        targetHarga: 1500000,
        deskripsi: 'Nike Air Force 1 White',
        status: 'wanted',
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(days: 7)),
      ),
      Wishlist(
        id: _uuid.v4(),
        userId: _userId,
        nama: 'Keyboard Mechanical',
        targetHarga: 800000,
        deskripsi: 'Keychron K2 / Royal Kludge',
        status: 'wanted',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  // ─── Helpers ───
  static Transaction _exp({
    required String kategori,
    required double nominal,
    required String deskripsi,
    required DateTime ts,
    required String accountId,
    List<String>? tags,
  }) {
    return Transaction(
      id: _uuid.v4(),
      type: 'pengeluaran',
      kategori: kategori,
      nominal: nominal,
      deskripsi: deskripsi,
      timestamp: ts,
      fromAccountId: accountId,
      tags: [...?tags, dummyTag],
    );
  }

  static Transaction _inc({
    required String kategori,
    required double nominal,
    required String deskripsi,
    required DateTime ts,
    required String accountId,
    List<String>? tags,
  }) {
    return Transaction(
      id: _uuid.v4(),
      type: 'pemasukan',
      kategori: kategori,
      nominal: nominal,
      deskripsi: deskripsi,
      timestamp: ts,
      toAccountId: accountId,
      tags: [...?tags, dummyTag],
    );
  }

  static double _randRange(double min, double max) {
    // Round to nearest 500 for realistic amounts
    final raw = min + _rng.nextDouble() * (max - min);
    return (raw / 500).round() * 500.0;
  }

  /// Marker tag to identify dummy transactions
  static const dummyTag = '#dummy';

  /// Check if a transaction is dummy data
  static bool isDummyTransaction(Transaction t) {
    return (t.tags?.contains(dummyTag) ?? false) || t.id.startsWith('dummy-');
  }

  /// Clear all dummy data from Hive boxes.
  /// Removes transactions with dummy marker, then resets accounts/categories/budgets.
  static Future<void> clearDummyData() async {
    // Clear dummy transactions
    final txBox = Hive.box<Transaction>('transactions');
    final dummyKeys = <dynamic>[];
    for (final key in txBox.keys) {
      final t = txBox.get(key);
      if (t != null && isDummyTransaction(t)) {
        dummyKeys.add(key);
      }
    }
    for (final key in dummyKeys) {
      await txBox.delete(key);
    }

    // Clear all accounts (dummy accounts don't have marker, just clear all)
    final accBox = Hive.box<Account>('accounts');
    await accBox.clear();

    // Clear categories
    final catBox = Hive.box<Category>('categories');
    await catBox.clear();

    // Clear budgets
    final budgetBox = Hive.box<Budget>('budgets');
    await budgetBox.clear();

    // Clear goals + records
    final goalsBox = Hive.box<FinancialGoal>('goals');
    await goalsBox.clear();
    final grBox = Hive.box<GoalRecord>('goal_records');
    await grBox.clear();

    // Clear wishlists
    final wBox = Hive.box<Wishlist>('wishlists');
    await wBox.clear();

    // Clear saldo aman
    final saBox = Hive.box<SaldoAmanConfig>('saldo_aman');
    await saBox.clear();
  }

  static T _pick<T>(List<T> list) {
    return list[_rng.nextInt(list.length)];
  }
}
