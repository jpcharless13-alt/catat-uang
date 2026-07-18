// Part file for CatatScreen: transaction processing (AI flow, updates, handlers)
part of 'package:catat_uang/screens/catat_screen.dart';
// ignore_for_file: invalid_use_of_protected_member, library_private_types_in_public_api

extension TransactionProcessor on _CatatScreenState {
  Future<void> processVoiceCommand(String teks) async {
    stopListening();
    if (!mounted) return;

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()));

    final preprocessedText = VoiceProcessingService.preprocessText(teks);

    if (mounted) Navigator.of(context).pop();

    await continueProcessingAfterDebug(preprocessedText, teks);
  }

  Future<void> continueProcessingAfterDebug(
      String preprocessedText, String originalText) async {
    if (!mounted) return;

    // ignore: avoid_print
    print("\n\n--- [TESTING LOG] START ---");
    // ignore: avoid_print
    print("--- [TESTING LOG] Mode: $_activeMode");
    // ignore: avoid_print
    print("--- [TESTING LOG] Input Text: $preprocessedText\n");

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()));

    // Local insight fallback for 'tanya' mode: answer from database without AI
    if (_activeMode == 'tanya') {
      final localInsight = _buildLocalInsight(preprocessedText);
      if (localInsight != null) {
        if (mounted) Navigator.of(context).pop();
        final insightWidget = Card(
          color: Colors.lightBlue.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(localInsight,
                style: Theme.of(context).textTheme.bodyLarge),
          ),
        );
        if (mounted) {
          setState(() => _aiInsightWidget = insightWidget);
        }
        // ignore: avoid_print
        print("--- [TESTING LOG] 'tanya' mode local insight used.\n");
        return;
      }
    }

    final result = await GeminiService.sendRequest(
      teks: preprocessedText,
      transaksi: _transaksi,
      accounts: _accounts,
      debtLoans: _debtLoans,
      categories: _categories,
      activeMode: _activeMode,
      defaultAccountId: _defaultAccountId ?? '',
      defaultIncomeAccountId: _defaultIncomeAccountId ?? '',
    );

    if (mounted) Navigator.of(context).pop();

    if (!mounted) return;

    // ignore: avoid_print
    print("--- [TESTING LOG] Gemini Raw Response: ${json.encode(result)}\n");

    if (result.containsKey('error')) {
      // ignore: avoid_print
      print("--- [TESTING LOG] Gemini returned an error: ${result['error']}");
      showErrorDialog("Error", result['error']);
      setState(() => _hasilRekaman = '');
      return;
    }

    List<Transaction> batchTransactions = [];
    bool actionHandledByAI = false;
    bool hasDebtLoanCall = false;

    final rawParts = result['parts'];
    if (rawParts is List && rawParts.isNotEmpty) {
      final part = rawParts[0];

      if (_activeMode == 'tanya') {
        final textResponse =
            part['text'] as String? ?? "Tidak ada jawaban dari AI.";
        // ignore: avoid_print
        print("--- [TESTING LOG] 'tanya' mode response: $textResponse\n");
        final insightWidget = Card(
          color: Colors.lightBlue.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(textResponse,
                style: Theme.of(context).textTheme.bodyLarge),
          ),
        );
        if (mounted) setState(() => _aiInsightWidget = insightWidget);
        actionHandledByAI = true;
      } else {
        // Prefer processing functionCall parts to avoid duplicate actions.
        final bool hasFunctionCall = rawParts.any(
          (p) => p is Map && p['functionCall'] != null,
        );

        if (hasFunctionCall) {
          // 1) Kumpulkan semua function call dulu
          final List<Map<String, dynamic>> functionCalls = [];
          for (final p in rawParts) {
            if (p is Map && p['functionCall'] != null) {
              // Intercept functionCall to fix AI misclassification for utang/piutang
              final fc = Map<String, dynamic>.from(p['functionCall']);
              if (fc['name'] == 'catatUtangPiutang') {
                final args = Map<String, dynamic>.from(fc['args'] ?? {});
                final q = preprocessedText.toLowerCase();

                // If "<nama> minjem|pinjem|pinjam|meminjam|menjem ..." -> this is PIUTANG (we lend out)
                final piutangPattern = RegExp(
                    r'^\s*[a-z0-9 ]+\s(minjem|pinjem|pinjam|meminjam|menjem)\b');
                // If "(minjem|pinjem|pinjam|meminjam|menjem) (dari|dr)\s+<nama>" -> this is UTANG (we borrow)
                final utangDariPattern = RegExp(
                    r'\b(minjem|pinjem|pinjam|meminjam|menjem)\s+(uang\s+)?(dari|dr)\s+[a-z0-9 ]+\b');

                if (piutangPattern.hasMatch(q)) {
                  args['tipe'] = 'piutang';
                } else if (utangDariPattern.hasMatch(q)) {
                  args['tipe'] = 'utang';
                }
                fc['args'] = args;
              }
              functionCalls.add(fc);
            }
          }

          // 2) Dedup: jika ada catatUtangPiutang, buang catatTransaksi yang mewakili pokok pinjaman yang sama
          final List<Map<String, dynamic>> filteredCalls = [];
          final loans = functionCalls
              .where((fc) => fc['name'] == 'catatUtangPiutang')
              .toList();
          hasDebtLoanCall = loans.isNotEmpty;

          for (final fc in functionCalls) {
            if (fc['name'] != 'catatTransaksi') {
              filteredCalls.add(fc);
              continue;
            }
            final args = Map<String, dynamic>.from(fc['args'] ?? {});
            final nominalTx = (args['nominal'] is num)
                ? (args['nominal'] as num).toDouble()
                : 0.0;
            final descTx = ((args['deskripsi'] as String?) ?? '').toLowerCase();

            bool isDuplicateOfLoan = false;
            for (final loanFc in loans) {
              final loanArgs = Map<String, dynamic>.from(loanFc['args'] ?? {});
              final namaPihak =
                  ((loanArgs['namaPihak'] as String?) ?? '').toLowerCase();
              final jumlahPokok = (loanArgs['jumlahPokok'] is num)
                  ? (loanArgs['jumlahPokok'] as num).toDouble()
                  : 0.0;

              if (nominalTx > 0 &&
                  jumlahPokok > 0 &&
                  (nominalTx - jumlahPokok).abs() < 0.0001 &&
                  (namaPihak.isEmpty ||
                      descTx.contains(namaPihak) ||
                      RegExp(r'\b(minjem|pinjem|pinjam|meminjam|menjem)\b')
                          .hasMatch(descTx))) {
                isDuplicateOfLoan = true;
                break;
              }
            }

            if (!isDuplicateOfLoan) {
              filteredCalls.add(fc);
            } else {
              // ignore: avoid_print
              print(
                  "[Processor] Dedup: catatTransaksi duplikat pokok pinjaman di-skip.");
            }
          }

          // 3) Eksekusi function call yang sudah difilter
          for (final fc in filteredCalls) {
            actionHandledByAI =
                await TransactionProcessingService.handleSingleFunctionCall(
                        fc,
                        batchTransactions,
                        _defaultAccountId ?? '',
                        _defaultIncomeAccountId ?? '') ||
                    actionHandledByAI;
          }
        } else {
          for (final p in rawParts) {
            if (p is Map && p['text'] is String) {
              actionHandledByAI =
                  await TransactionProcessingService.handleTextWrappedJson(
                          p['text'],
                          batchTransactions,
                          _defaultAccountId ?? '',
                          _defaultIncomeAccountId ?? '') ||
                      actionHandledByAI;
            }
          }
        }
      }
    }

    // Persist whatever we have from the AI. If nothing, show an error.
    if (batchTransactions.isNotEmpty) {
      // ignore: avoid_print
      print(
          "--- [TESTING LOG] Transactions created: ${batchTransactions.length}");
      for (var tx in batchTransactions) {
        // ignore: avoid_print
        print(
            "--- [TESTING LOG]   - Desc: ${tx.deskripsi}, Nominal: ${tx.nominal}, Type: ${tx.type}, Date: ${tx.timestamp}");
      }
      // ignore: avoid_print
      print("\n");

      await handleNewTransactions(batchTransactions);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text('${batchTransactions.length} transaksi berhasil dicatat!'),
          backgroundColor: Colors.green,
        ));
      }
    } else {
      // ignore: avoid_print
      print(
          "--- [TESTING LOG] No transactions were created from the response.\n");
      // Jangan tampilkan error jika ini adalah mode wawasan, karena wawasan tidak selalu menghasilkan transaksi.
      if (_activeMode != 'tanya') {
        if (hasDebtLoanCall) {
          // DebtLoan entity created/updated without transactions; refresh data so UI reflects changes
          await initHive();
        } else {
          showErrorDialog("Error", "Tidak dapat memproses perintah Anda.");
        }
      }
    }

    if (!actionHandledByAI && mounted) {
      await Hive.box<FeedbackEntry>('feedback_entries').add(
        FeedbackEntry(
          id: const Uuid().v4(),
          userId: 'default_user',
          originalSpokenText: originalText,
          originalAiResponse: json.encode(result['raw_response']),
          timestamp: DateTime.now(),
        ),
      );
    }

    if (mounted) {
      _bestSpeechBuffer = '';
      setState(() => _hasilRekaman = '');
    }

    // ignore: avoid_print
    print("--- [TESTING LOG] END ---\n\n");
  }

  Future<void> handleNewTransactions(List<Transaction> newTransactions) async {
    if (newTransactions.isEmpty || !mounted) return;

    // ignore: avoid_print
    print(
        "--- [Processor] handleNewTransactions dipanggil dengan ${newTransactions.length} item ---");

    final transactionBox = Hive.box<Transaction>('transactions');

    for (var newTransaction in newTransactions) {
      // ignore: avoid_print
      print(
          "[Processor] Menyimpan ke Hive: ${newTransaction.deskripsi} - ${newTransaction.nominal}");
      await transactionBox.add(newTransaction);
      await TransactionProcessingService.updateAccountBalances(newTransaction);
      await TransactionProcessingService.updateFinancialGoalProgress(
          newTransaction);
      await TransactionProcessingService.updateDebtLoanPaymentStatus(
          newTransaction);

      // Sync with API
      await ApiService.createTransaction({
        'id': newTransaction.id,
        'type': newTransaction.type,
        'kategori': newTransaction.kategori,
        'nominal': newTransaction.nominal,
        'deskripsi': newTransaction.deskripsi,
        'timestamp': newTransaction.timestamp.toIso8601String(),
        if (newTransaction.debtLoanId != null)
          'debtLoanId': newTransaction.debtLoanId,
        if (newTransaction.fromAccountId != null)
          'fromAccountId': newTransaction.fromAccountId,
        if (newTransaction.toAccountId != null)
          'toAccountId': newTransaction.toAccountId,
        if (newTransaction.linkedGoalId != null)
          'linkedGoalId': newTransaction.linkedGoalId,
        if (newTransaction.tags != null) 'tags': newTransaction.tags,
      });
    }
    // "Nuklir" option: Panggil initHive untuk reload semua data dari database
    // dan memicu satu setState() yang bersih untuk menyinkronkan UI.
    if (mounted) {
      await initHive();
    }
  }

  // Build local insight answer for 'tanya' mode. Return null if not handled.
  String? _buildLocalInsight(String text) {
    try {
      final q = text.toLowerCase().trim();

      // Determine time range
      DateTime now = DateTime.now();
      DateTime start;
      DateTime end;

      if (q.contains('hari ini')) {
        start = DateTime(now.year, now.month, now.day);
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
      } else if (q.contains('kemarin')) {
        final y = now.subtract(const Duration(days: 1));
        start = DateTime(y.year, y.month, y.day);
        end = DateTime(y.year, y.month, y.day, 23, 59, 59);
      } else if (q.contains('bulan ini')) {
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
      } else if (q.contains('tahun ini')) {
        start = DateTime(now.year, 1, 1);
        end = DateTime(now.year, 12, 31, 23, 59, 59);
      } else {
        // Default to current month if timeframe not explicitly mentioned
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
      }

      bool askingIncome = q.contains('pemasukan') || q.contains('masuk');
      bool askingExpense = q.contains('pengeluaran') ||
          q.contains('keluar') ||
          q.contains('bayar') ||
          q.contains('beli');
      bool askingTransfer = q.contains('transfer');
      bool askingSaldo = q.contains('saldo');
      bool askingUtang = q.contains('utang');
      bool askingPiutang = q.contains('piutang');

      final inRange = _transaksi.where(
          (t) => !t.timestamp.isBefore(start) && !t.timestamp.isAfter(end));

      final formatCurrency = NumberFormat.currency(
          locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

      if (askingIncome && !askingExpense && !askingTransfer) {
        final sum = inRange
            .where((t) => t.type == 'pemasukan')
            .fold<double>(0.0, (s, t) => s + t.nominal);
        return "Pemasukan pada periode tersebut: ${formatCurrency.format(sum)}";
      }

      if (askingExpense && !askingIncome && !askingTransfer) {
        final sum = inRange
            .where((t) => t.type == 'pengeluaran')
            .fold<double>(0.0, (s, t) => s + t.nominal);
        return "Pengeluaran pada periode tersebut: ${formatCurrency.format(sum)}";
      }

      if (askingTransfer && !askingIncome && !askingExpense) {
        final sum = inRange
            .where((t) => t.type == 'transfer')
            .fold<double>(0.0, (s, t) => s + t.nominal);
        return "Total transfer pada periode tersebut: ${formatCurrency.format(sum)}";
      }

      if (askingSaldo) {
        // saldo seluruh akun
        double totalSaldo =
            _accounts.fold(0.0, (sum, a) => sum + a.saldoSaatIni);
        return "Total saldo seluruh akun saat ini: ${formatCurrency.format(totalSaldo)}";
      }

      if (askingUtang || askingPiutang) {
        // Ringkasan utang/piutang
        double sisaUtang = _debtLoans
            .where((dl) => dl.tipe == 'utang')
            .fold(0.0, (sum, dl) => sum + (dl.jumlahPokok - dl.jumlahTerbayar));
        double sisaPiutang = _debtLoans
            .where((dl) => dl.tipe == 'piutang')
            .fold(0.0, (sum, dl) => sum + (dl.jumlahPokok - dl.jumlahTerbayar));

        if (askingUtang && !askingPiutang) {
          return "Sisa utang saat ini: ${formatCurrency.format(sisaUtang)}";
        } else if (askingPiutang && !askingUtang) {
          return "Sisa piutang saat ini: ${formatCurrency.format(sisaPiutang)}";
        } else {
          return "Sisa utang: ${formatCurrency.format(sisaUtang)} | Sisa piutang: ${formatCurrency.format(sisaPiutang)}";
        }
      }

      // If not matched, return null to let AI handle
      return null;
    } catch (_) {
      return null;
    }
  }
}
