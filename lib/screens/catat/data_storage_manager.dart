// Part file for CatatScreen: data storage management (Hive operations, CSV export)
part of 'package:catat_uang/screens/catat_screen.dart';
// ignore_for_file: invalid_use_of_protected_member, library_private_types_in_public_api

extension DataStorageManager on _CatatScreenState {
  Future<void> initHive() async {
    final transactionBox = await Hive.openBox<Transaction>('transactions');
    final budgetBox = await Hive.openBox<Budget>('budgets');
    final goalBox = await Hive.openBox<FinancialGoal>('goals');
    final settingsBox = await Hive.openBox('settings');
    final accountBox = await Hive.openBox<Account>('accounts');
    final categoryBox = await Hive.openBox<Category>('categories');
    final debtLoanBox = await Hive.openBox<DebtLoan>('debt_loans');
    await Hive.openBox<RecurringTransaction>('recurring_transactions');

    if (mounted) {
      _transaksi = transactionBox.values.toList();
      _anggaran = budgetBox.values.toList();
      _financialGoals = goalBox.values.toList();
      _accounts = accountBox.values.toList();
      _categories = categoryBox.values.toList();
      _debtLoans = debtLoanBox.values.toList();
      // PERBAIKAN DI SINI: Variabel yang tidak terpakai dihapus
      // _recurringTransactions = recurringTransactionBox.values.toList();

      _categoryMapping = Map<String, String>.from(
          settingsBox.get('categoryMapping', defaultValue: {}));

      _personaAktif = settingsBox.get('notification_persona',
          defaultValue: 'Gaya Hidup Kekinian');

      _defaultAccountId = settingsBox.get('defaultAccountId');
      _defaultIncomeAccountId = settingsBox.get('defaultIncomeAccountId');

      if ((_defaultAccountId == null || (_defaultAccountId?.isEmpty ?? true)) &&
          _accounts.isNotEmpty) {
        _defaultAccountId = _accounts.first.id;
        settingsBox.put('defaultAccountId', _defaultAccountId);
      }
      if ((_defaultIncomeAccountId == null ||
              (_defaultIncomeAccountId?.isEmpty ?? true)) &&
          _accounts.isNotEmpty) {
        _defaultIncomeAccountId = _accounts.first.id;
        settingsBox.put('defaultIncomeAccountId', _defaultIncomeAccountId);
      }

      _transaksi.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      await processRecurringTransactions();
      _recalculateDebtStatus();
      // Pastikan UI ter-refresh setelah data Hive dimuat/berubah
      setState(() {});
    }
  }

  Future<dynamic> findHiveKeyForTransaction(String transactionId) async {
    final box = await Hive.openBox<Transaction>('transactions');
    final Map<dynamic, Transaction> map = box.toMap();
    return map.keys
        .firstWhere((key) => map[key]!.id == transactionId, orElse: () => null);
  }

  Future<void> exportToCsv() async {
    if (_transaksi.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak ada data untuk diekspor.')));
      }
      return;
    }
    List<List<dynamic>> rows = [];
    rows.add([
      'ID',
      'Tanggal',
      'Tipe',
      'Kategori',
      'Deskripsi',
      'Nominal',
      'Akun Asal',
      'Akun Tujuan',
    ]);
    for (var t in _transaksi) {
      final fromAccount = _accounts
          .where((a) => a.id == t.fromAccountId)
          .map((a) => a.namaAkun)
          .firstOrNull;
      final toAccount = _accounts
          .where((a) => a.id == t.toAccountId)
          .map((a) => a.namaAkun)
          .firstOrNull;

      rows.add([
        t.id,
        DateFormat('yyyy-MM-dd HH:mm').format(t.timestamp),
        t.type,
        t.kategori,
        t.deskripsi,
        t.nominal,
        fromAccount ?? '',
        toAccount ?? '',
      ]);
    }
    String csv = const ListToCsvConverter().convert(rows);
    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/laporan_keuangan_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);
    await file.writeAsString(csv);

    // Share file menggunakan API lama (deprecated) dengan ignore untuk stabilitas API
    // ignore: deprecated_member_use
    await Share.shareXFiles(
      [XFile(path)],
      text: 'Berikut adalah laporan keuangan Anda.',
    );
  }

  Future<void> recalculateGoalProgressOnEdit(
      {required Transaction oldTransaction,
      required Transaction newTransaction}) async {
    final goalBox = Hive.box<FinancialGoal>('goals');
    if (oldTransaction.linkedGoalId != null) {
      final oldGoal = goalBox.get(oldTransaction.linkedGoalId);
      if (oldGoal != null) {
        final updatedGoal = oldGoal.copyWith(
          danaTerkumpul: oldGoal.danaTerkumpul - oldTransaction.nominal,
        );
        await goalBox.put(updatedGoal.id, updatedGoal);
      }
    }
    if (newTransaction.linkedGoalId != null) {
      final newGoal = goalBox.get(newTransaction.linkedGoalId);
      if (newGoal != null) {
        final updatedGoal = newGoal.copyWith(
          danaTerkumpul: newGoal.danaTerkumpul + newTransaction.nominal,
        );
        await goalBox.put(updatedGoal.id, updatedGoal);
      }
    }
  }

  Future<void> updateDebtLoanStatusOnEdit(
      {required Transaction oldTransaction,
      required Transaction newTransaction}) async {
    final debtLoansBox = Hive.box<DebtLoan>('debt_loans');

    if (oldTransaction.debtLoanId != null) {
      final debtLoan = debtLoansBox.get(oldTransaction.debtLoanId);
      if (debtLoan != null) {
        double revertedJumlahTerbayar = debtLoan.jumlahTerbayar;
        if (oldTransaction.type == 'pengeluaran' && debtLoan.tipe == 'utang') {
          revertedJumlahTerbayar -= oldTransaction.nominal;
        } else if (oldTransaction.type == 'pemasukan' &&
            debtLoan.tipe == 'piutang') {
          revertedJumlahTerbayar -= oldTransaction.nominal;
        }
        await debtLoansBox.put(debtLoan.id,
            debtLoan.copyWith(jumlahTerbayar: revertedJumlahTerbayar));
      }
    }

    if (newTransaction.debtLoanId != null) {
      final debtLoan = debtLoansBox.get(newTransaction.debtLoanId);
      if (debtLoan != null) {
        double newJumlahTerbayar = debtLoan.jumlahTerbayar;
        if (newTransaction.type == 'pengeluaran' && debtLoan.tipe == 'utang') {
          newJumlahTerbayar += newTransaction.nominal;
        } else if (newTransaction.type == 'pemasukan' &&
            debtLoan.tipe == 'piutang') {
          newJumlahTerbayar += newTransaction.nominal;
        }
        await debtLoansBox.put(
            debtLoan.id, debtLoan.copyWith(jumlahTerbayar: newJumlahTerbayar));
      }
    }
  }

  Future<void> updateAccountBalancesOnEdit(
      {required Transaction oldTransaction,
      required Transaction newTransaction}) async {
    final accountsBox = Hive.box<Account>('accounts');

    if (oldTransaction.fromAccountId != null) {
      final account = accountsBox.get(oldTransaction.fromAccountId);
      if (account != null) {
        await accountsBox.put(
            account.id,
            account.copyWith(
                saldoSaatIni: account.saldoSaatIni + oldTransaction.nominal));
      }
    }
    if (oldTransaction.toAccountId != null) {
      final account = accountsBox.get(oldTransaction.toAccountId);
      if (account != null) {
        await accountsBox.put(
            account.id,
            account.copyWith(
                saldoSaatIni: account.saldoSaatIni - oldTransaction.nominal));
      }
    }

    if (newTransaction.fromAccountId != null) {
      final account = accountsBox.get(newTransaction.fromAccountId);
      if (account != null) {
        await accountsBox.put(
            account.id,
            account.copyWith(
                saldoSaatIni: account.saldoSaatIni - newTransaction.nominal));
      }
    }
    if (newTransaction.toAccountId != null) {
      final account = accountsBox.get(newTransaction.toAccountId);
      if (account != null) {
        await accountsBox.put(
            account.id,
            account.copyWith(
                saldoSaatIni: account.saldoSaatIni + newTransaction.nominal));
      }
    }
  }

  Future<void> processRecurringTransactions() async {
    final recurringBox =
        Hive.box<RecurringTransaction>('recurring_transactions');
    final transactionBox = Hive.box<Transaction>('transactions');
    final now = DateTime.now();

    for (var recurring in recurringBox.values) {
      if (recurring.nextDueDate.isBefore(now) ||
          recurring.nextDueDate.isAtSameMomentAs(now)) {
        final newTransaction = Transaction(
          id: const Uuid().v4(),
          type: recurring.type,
          kategori: recurring.kategori,
          nominal: recurring.nominal,
          deskripsi: '${recurring.deskripsi} (Otomatis)',
          timestamp: now,
          fromAccountId: recurring.fromAccountId,
          toAccountId: recurring.toAccountId,
          linkedGoalId: recurring.linkedGoalId,
          debtLoanId: recurring.debtLoanId,
        );

        await transactionBox.add(newTransaction);
        await TransactionProcessingService.updateAccountBalances(
            newTransaction);
        await TransactionProcessingService.updateFinancialGoalProgress(
            newTransaction);
        await TransactionProcessingService.updateDebtLoanPaymentStatus(
            newTransaction);

        DateTime nextDue;
        switch (recurring.frekuensi.toLowerCase()) {
          case 'harian':
            nextDue = recurring.nextDueDate.add(const Duration(days: 1));
            break;
          case 'mingguan':
            nextDue = recurring.nextDueDate.add(const Duration(days: 7));
            break;
          case 'bulanan':
            nextDue = DateTime(recurring.nextDueDate.year,
                recurring.nextDueDate.month + 1, recurring.nextDueDate.day);
            break;
          case 'tahunan':
            nextDue = DateTime(recurring.nextDueDate.year + 1,
                recurring.nextDueDate.month, recurring.nextDueDate.day);
            break;
          default:
            nextDue = recurring.nextDueDate.add(const Duration(days: 30));
        }

        final updatedRecurring = recurring.copyWith(nextDueDate: nextDue);
        // PERBAIKAN DI SINI: Menggunakan recurring.id sebagai key
        await recurringBox.put(recurring.id, updatedRecurring);
      }
    }
  }
}
