// Part file for CatatScreen: navigation utilities and dialogs (routing, deletes, error dialogs)
part of 'package:catat_uang/screens/catat_screen.dart';
// ignore_for_file: invalid_use_of_protected_member, library_private_types_in_public_api

extension NavigationManager on _CatatScreenState {
  void showErrorDialog(String title, String content) {
    if (!mounted) return;
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text(title),
                content: SingleChildScrollView(child: Text(content)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'))
                ]));
  }

  Future<bool> navigateToTransactionForm(
      {Transaction? transaction, String? type}) async {
    final result = await Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => TransactionScreen(
              transaction: transaction,
              initialType: type,
            )));

    if (result == null) {
      return false;
    }

    bool dataChanged = false;
    if (result is Transaction) {
      final transactionBox = Hive.box<Transaction>('transactions');
      if (transaction != null) {
        final index = _transaksi.indexWhere((t) => t.id == result.id);
        if (index != -1) {
          await recalculateGoalProgressOnEdit(
              oldTransaction: _transaksi[index], newTransaction: result);
          await updateDebtLoanStatusOnEdit(
              oldTransaction: _transaksi[index], newTransaction: result);
          await updateAccountBalancesOnEdit(
              oldTransaction: _transaksi[index], newTransaction: result);

          final key = await findHiveKeyForTransaction(result.id);
          if (key != null) await transactionBox.put(key, result);
          // Sync edit with API
          await ApiService.updateTransaction(result.id, {
            'type': result.type,
            'kategori': result.kategori,
            'nominal': result.nominal,
            'deskripsi': result.deskripsi,
            'timestamp': result.timestamp.toIso8601String(),
            if (result.debtLoanId != null) 'debtLoanId': result.debtLoanId,
            if (result.fromAccountId != null) 'fromAccountId': result.fromAccountId,
            if (result.toAccountId != null) 'toAccountId': result.toAccountId,
          });
          dataChanged = true;
        }
      } else {
        await handleNewTransactions([result]);
        dataChanged = true;
      }
    } else if (result is List) {
      // Untuk Utang/Piutang baru
      for (final item in result) {
        if (item is Transaction) await handleNewTransactions([item]);
        if (item is DebtLoan) {
          await Hive.box<DebtLoan>('debt_loans').put(item.id, item);
          await ApiService.createDebtLoan({
            'id': item.id,
            'namaPihak': item.namaPihak,
            'tipe': item.tipe,
            'jumlahPokok': item.jumlahPokok,
            'jumlahTerbayar': item.jumlahTerbayar,
            'tanggalMulai': item.tanggalMulai.toIso8601String(),
            if (item.tanggalJatuhTempo != null)
              'tanggalJatuhTempo': item.tanggalJatuhTempo!.toIso8601String(),
            'deskripsi': item.deskripsi,
            if (item.cicilanBulanan != null) 'cicilanBulanan': item.cicilanBulanan,
            if (item.tenorBulan != null) 'tenorBulan': item.tenorBulan,
          });
        }
      }
      dataChanged = true;
    } else if (result is DebtLoan) {
      await Hive.box<DebtLoan>('debt_loans').put(result.id, result);
      await ApiService.createDebtLoan({
        'id': result.id,
        'namaPihak': result.namaPihak,
        'tipe': result.tipe,
        'jumlahPokok': result.jumlahPokok,
        'jumlahTerbayar': result.jumlahTerbayar,
        'tanggalMulai': result.tanggalMulai.toIso8601String(),
        if (result.tanggalJatuhTempo != null)
          'tanggalJatuhTempo': result.tanggalJatuhTempo!.toIso8601String(),
        'deskripsi': result.deskripsi,
      });
      dataChanged = true;
    } else if (result is RecurringTransaction) {
      await Hive.box<RecurringTransaction>('recurring_transactions')
          .put(result.id, result);
      dataChanged = true;
    } else if (result is Account) {
      await Hive.box<Account>('accounts').put(result.id, result);
      dataChanged = true;
    } else if (result is Category) {
      await Hive.box<Category>('categories').put(result.id, result);
      dataChanged = true;
    }

    if (dataChanged) {
      await initHive();
    }
    return dataChanged;
  }

  Future<void> navigateToFilteredList() async {
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => const TransactionListScreen(),
    ));
    await initHive();
  }

  Future<void> navigateToDebtReport() async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DebtReportScreen(
          transaksi: _transaksi,
          debtLoans: _debtLoans,
          onUpdate: (updatedTransactions, updatedDebtLoans) async {
            // Callback tidak diperlukan lagi karena data di-refresh saat pop
          },
        ),
      ),
    );
    await initHive();
  }

  Future<void> navigateToBudgetScreen() async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BudgetScreen(
          budgets: _anggaran,
          transactions: _transaksi,
          categories: _categories,
          onUpdate: (updatedBudgets) async {
            // Callback tidak diperlukan lagi
          },
        ),
      ),
    );
    await initHive();
  }

  Future<void> navigateToReportScreen() async {
    if (!mounted) return;
    final allExpenseCategories = _transaksi
        .where((t) => t.type == 'pengeluaran')
        .map((t) => t.kategori)
        .toSet()
        .toList();
    final updatedMapping = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReportScreen(
          transactions: _transaksi,
          categoryMapping: _categoryMapping,
          activePersona: _personaAktif, // PERBAIKAN DI SINI
          allExpenseCategories: allExpenseCategories,
          categories: _categories,
        ),
      ),
    );
    if (updatedMapping != null && updatedMapping is Map<String, String>) {
      _categoryMapping = updatedMapping;
      Hive.box('settings').put('categoryMapping', updatedMapping);
    }
  }

  Future<void> navigateToFinancialGoalsScreen() async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FinancialGoalsScreen(
          goals: _financialGoals,
          onUpdate: (updatedGoals) async {
            // Callback tidak diperlukan lagi
          },
        ),
      ),
    );
    await initHive();
  }

  Future<void> navigateToAccountList() async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AccountListScreen()),
    );
    await initHive();
  }

  Future<void> deleteTransaction(String id) async {
    final transactionBox = Hive.box<Transaction>('transactions');
    final transactionToDelete = _transaksi.firstWhere((t) => t.id == id,
        orElse: () => Transaction.empty());
    if (transactionToDelete.id.isEmpty) return;

    // Revert balance changes and other side effects
    await TransactionProcessingService.updateAccountBalances(
        transactionToDelete.copyWith(nominal: -transactionToDelete.nominal));
    await TransactionProcessingService.updateFinancialGoalProgress(
        transactionToDelete.copyWith(nominal: -transactionToDelete.nominal));
    await TransactionProcessingService.updateDebtLoanPaymentStatus(
        transactionToDelete.copyWith(nominal: -transactionToDelete.nominal));

    final key = await findHiveKeyForTransaction(id);
    if (key != null) await transactionBox.delete(key);
    await ApiService.deleteTransaction(id);

    if (mounted) {
      await initHive();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Transaksi berhasil dihapus.'),
          backgroundColor: AppTokens.statusCritical));
    }
  }
}
