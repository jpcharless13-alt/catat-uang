import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/screens/budget_screen.dart';
import 'package:catat_uang/screens/debt_report_screen.dart';
import 'package:catat_uang/screens/financial_goals_screen.dart';
import 'package:catat_uang/screens/report_screen.dart';
import 'package:catat_uang/screens/transaction_screen.dart';
import 'package:catat_uang/services/gemini_service.dart';
import 'package:catat_uang/services/voice_processing_service.dart';
import 'package:catat_uang/services/transaction_processing_service.dart';
import 'package:catat_uang/widgets/input_action_buttons.dart';
import 'package:catat_uang/widgets/totals_card.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';

class CatatScreen extends StatefulWidget {
  const CatatScreen({super.key});
  @override
  State<CatatScreen> createState() => _CatatScreenState();
}

class _CatatScreenState extends State<CatatScreen> {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _hasilRekaman = '';
  // Buffer untuk menyimpan partial speech paling informatif selama sesi mic
  String _bestSpeechBuffer = '';
  List<Transaction> _transaksi = [];
  List<Budget> _anggaran = [];
  bool _isListening = false;
  String _selectedFilter = 'Semua';
  Widget? _aiInsightWidget;
  String _activeMode = 'catat';
  String _personaAktif = 'Gen Z';
  Map<String, String> _categoryMapping = {};
  List<FinancialGoal> _financialGoals = [];

  Map<String, Map<String, double>> _debtStatusMap = {};

  late Future<void> _initHiveFuture;

  @override
  void initState() {
    super.initState();
    _initHiveFuture = _initHive();
    _initSpeech();
  }

  void _recalculateDebtStatus() {
    final newDebtStatusMap = <String, Map<String, double>>{};
    final debtCategories = _transaksi
        .where((t) => t.type == 'utang' || t.type == 'piutang')
        .map((t) => t.kategori)
        .toSet();

    for (var kategori in debtCategories) {
      final totalDebtValue = _transaksi
          .where((t) =>
              (t.type == 'utang' || t.type == 'piutang') &&
              t.kategori == kategori)
          .fold(0.0, (sum, item) => sum + item.nominal);

      final masterType = _transaksi
          .firstWhere(
              (t) =>
                  t.kategori == kategori &&
                  (t.type == 'utang' || t.type == 'piutang'),
              orElse: () => Transaction.empty())
          .type;

      if (masterType.isEmpty) continue;

      final paymentType = masterType == 'utang' ? 'pengeluaran' : 'pemasukan';

      final totalPaid = _transaksi
          .where((p) => p.type == paymentType && p.kategori == kategori)
          .fold(0.0, (sum, payment) => sum + payment.nominal);

      newDebtStatusMap[kategori] = {
        'total': totalDebtValue,
        'paid': totalPaid,
        'remaining': totalDebtValue - totalPaid,
      };
    }
    if (newDebtStatusMap.toString() != _debtStatusMap.toString()) {
      if (mounted) {
        setState(() {
          _debtStatusMap = newDebtStatusMap;
        });
      }
    }
  }

  Future<void> _initHive() async {
    final transactionBox = await Hive.openBox<Transaction>('transactions');
    final budgetBox = await Hive.openBox<Budget>('budgets');
    final goalBox = await Hive.openBox<FinancialGoal>('goals');
    final settingsBox = await Hive.openBox('settings');
    if (mounted) {
      _transaksi = transactionBox.values.toList();
      _anggaran = budgetBox.values.toList();
      _financialGoals = goalBox.values.toList();
      _categoryMapping = Map<String, String>.from(
          settingsBox.get('categoryMapping', defaultValue: {}));
      _personaAktif = settingsBox.get('personaAktif', defaultValue: 'Gen Z');
      _transaksi.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      _recalculateDebtStatus();
      setState(() {});
    }
  }

  Future<dynamic> _findHiveKeyForTransaction(String transactionId) async {
    final box = await Hive.openBox<Transaction>('transactions');
    final Map<dynamic, Transaction> map = box.toMap();
    return map.keys
        .firstWhere((key) => map[key]!.id == transactionId, orElse: () => null);
  }

  Future<void> _exportToCsv() async {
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
    ]);
    for (var t in _transaksi) {
      rows.add([
        t.id,
        DateFormat('yyyy-MM-dd HH:mm').format(t.timestamp),
        t.type,
        t.kategori,
        t.deskripsi,
        t.nominal,
      ]);
    }
    String csv = const ListToCsvConverter().convert(rows);
    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/laporan_keuangan_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);
    await file.writeAsString(csv);
    await share_plus.Share.share(
      'Berikut adalah laporan keuangan Anda.',
      subject: 'Laporan Keuangan',
    );
  }

  void _navigateToTransactionForm(
      {Transaction? transaction, String? type}) async {
    final debtCategories = _transaksi
        .where((t) => t.type == 'utang' || t.type == 'piutang')
        .map((t) => t.kategori)
        .toSet();
    final trxCategories = _transaksi.map((t) => t.kategori).toSet();
    final budgetCategories = _anggaran.map((b) => b.kategori).toSet();
    final allCategories = {
      ...debtCategories,
      ...trxCategories,
      ...budgetCategories
    }.toList()
      ..sort();

    final result = await Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => TransactionScreen(
              transaction: transaction,
              initialType: type,
              existingCategories: debtCategories.toList(),
              allCategories: allCategories,
              financialGoals: _financialGoals,
            )));

    if (result != null) {
      bool dataChanged = false;
      if (result is Transaction) {
        final transactionBox = Hive.box<Transaction>('transactions');
        if (transaction != null) {
          final index = _transaksi.indexWhere((t) => t.id == result.id);
          if (index != -1) {
            _recalculateGoalProgressOnEdit(
                oldTransaction: _transaksi[index], newTransaction: result);
            _transaksi[index] = result;
            final key = await _findHiveKeyForTransaction(result.id);
            if (key != null) transactionBox.put(key, result);
            dataChanged = true;
          }
        } else {
          _handleBatchNewTransactions([result]);
          dataChanged = true;
        }
      } else if (result is List<Transaction>) {
        _handleBatchNewTransactions(result);
        dataChanged = true;
      }

      if (dataChanged && mounted) {
        _recalculateDebtStatus();
        setState(() {});
      }
    }
  }

  void _recalculateGoalProgressOnEdit(
      {required Transaction oldTransaction,
      required Transaction newTransaction}) {
    final goalBox = Hive.box<FinancialGoal>('goals');
    if (oldTransaction.linkedGoalId != null) {
      final oldGoalIndex = _financialGoals
          .indexWhere((g) => g.id == oldTransaction.linkedGoalId);
      if (oldGoalIndex != -1) {
        final oldGoal = _financialGoals[oldGoalIndex];
        final updatedGoal = oldGoal.copyWith(
          danaTerkumpul: oldGoal.danaTerkumpul - oldTransaction.nominal,
        );
        _financialGoals[oldGoalIndex] = updatedGoal;
        goalBox.putAt(oldGoalIndex, updatedGoal);
      }
    }
    if (newTransaction.linkedGoalId != null) {
      final newGoalIndex = _financialGoals
          .indexWhere((g) => g.id == newTransaction.linkedGoalId);
      if (newGoalIndex != -1) {
        final newGoal = _financialGoals[newGoalIndex];
        final updatedGoal = newGoal.copyWith(
          danaTerkumpul: newGoal.danaTerkumpul + newTransaction.nominal,
        );
        _financialGoals[newGoalIndex] = updatedGoal;
        goalBox.putAt(newGoalIndex, updatedGoal);
      }
    }
  }

  void _handleBatchNewTransactions(List<Transaction> newTransactions) {
    if (newTransactions.isEmpty || !mounted) return;

    final transactionBox = Hive.box<Transaction>('transactions');
    final goalBox = Hive.box<FinancialGoal>('goals');
    List<Transaction> transactionsToAdd = [];

    for (var newTransaction in newTransactions) {
      transactionsToAdd.add(newTransaction);
      transactionBox.add(newTransaction);

      if (newTransaction.type == 'piutang' && newTransaction.isNewLoan) {
        final expenseTransaction = Transaction(
          id: '${newTransaction.id}_expense',
          type: 'pengeluaran',
          kategori: 'Piutang: ${newTransaction.kategori}',
          nominal: newTransaction.nominal,
          deskripsi: 'Memberi pinjaman kepada ${newTransaction.kategori}',
          timestamp:
              newTransaction.timestamp.add(const Duration(milliseconds: 1)),
        );
        transactionsToAdd.add(expenseTransaction);
        transactionBox.add(expenseTransaction);
      }

      if (newTransaction.linkedGoalId != null) {
        final goalIndex = _financialGoals
            .indexWhere((g) => g.id == newTransaction.linkedGoalId);
        if (goalIndex != -1) {
          final goal = _financialGoals[goalIndex];
          final updatedGoal = goal.copyWith(
              danaTerkumpul: goal.danaTerkumpul + newTransaction.nominal);
          _financialGoals[goalIndex] = updatedGoal;
          goalBox.putAt(goalIndex, updatedGoal);
        }
      }
    }

    setState(() {
      _transaksi.addAll(transactionsToAdd);
      _transaksi.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _recalculateDebtStatus();
    });
  }

  void _deleteTransaction(String id) async {
    final transactionBox = Hive.box<Transaction>('transactions');
    final transactionToDelete = _transaksi.firstWhere((t) => t.id == id,
        orElse: () => Transaction.empty());
    if (transactionToDelete.id.isEmpty) return;

    if (transactionToDelete.linkedGoalId != null) {
      _recalculateGoalProgressOnEdit(
          oldTransaction: transactionToDelete,
          newTransaction: Transaction.empty().copyWith(id: 'dummy'));
    }
    final key = await _findHiveKeyForTransaction(id);
    if (key != null) transactionBox.delete(key);

    setState(() {
      _transaksi.removeWhere((t) => t.id == id);
      _recalculateDebtStatus();
    });

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Transaksi berhasil dihapus.'),
        backgroundColor: Colors.red));
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    if (mounted) setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (mounted) {
      setState(() => _hasilRekaman = result.recognizedWords);
      // Debug: Print semua hasil speech recognition
      print(
          "🎤 SPEECH RESULT: '${result.recognizedWords}' (final: ${result.finalResult})");
    }

    final spoken = result.recognizedWords;

    // Update buffer pada partial results untuk menyimpan teks paling informatif
    if (!result.finalResult) {
      if (spoken.trim().isNotEmpty) {
        final prev = _bestSpeechBuffer;
        final pick =
            VoiceProcessingService.selectBestSpeechCandidate(spoken, prev);
        if (pick != prev) {
          _bestSpeechBuffer = pick;
          print("🧠 STT BUFFER UPDATE: '$_bestSpeechBuffer'");
        }
      }
      return;
    }

    // Saat final, pilih kandidat terbaik antara final vs buffer
    String candidate = VoiceProcessingService.selectBestSpeechCandidate(
        spoken, _bestSpeechBuffer);
    print(
        "🧠 STT FINAL PICK: '$candidate' (from final='${spoken}', buffer='$_bestSpeechBuffer')");
    if (candidate.trim().isNotEmpty) {
      // Reset buffer untuk mencegah residu angka terbawa ke perintah berikutnya
      final toProcess = candidate;
      _bestSpeechBuffer = '';
      _processVoiceCommand(toProcess);
    }
  }

  void _startListening(String mode) {
    setState(() {
      _activeMode = mode;
      _isListening = true;
      _aiInsightWidget = null;
      _bestSpeechBuffer = '';
    });
    _speechToText.listen(
      onResult: _onSpeechResult,
      localeId: 'id_ID',
      listenFor: const Duration(seconds: 45), // Lebih lama
      pauseFor: const Duration(seconds: 10), // Lebih lama menunggu (tuning)
      listenOptions: SpeechListenOptions(
        partialResults: true,
        onDevice: false, // Gunakan cloud recognition yang lebih akurat
        listenMode: ListenMode
            .dictation, // Mode dictation agar tidak cepat mengunci final
      ),
    );
  }

  void _stopListening() {
    if (_isListening && mounted) {
      _speechToText.stop();
      setState(() => _isListening = false);
    }
  }

  void _toggleListening(String mode) async {
    if (!_speechEnabled) return;

    if (_isListening) {
      _stopListening();
    } else {
      bool available = await _speechToText.initialize();
      if (!mounted) return;

      if (available) {
        _startListening(mode);
      }
    }
  }

  void _showErrorDialog(String title, String content, {String? rawResponse}) {
    if (!mounted) return;
    final fullContent = rawResponse != null
        ? '$content\n\nJawaban mentah:\n\n$rawResponse'
        : content;
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text(title),
                content: SingleChildScrollView(child: Text(fullContent)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'))
                ]));
  }

  Future<void> _processVoiceCommand(String teks) async {
    _stopListening();
    if (!mounted) return;

    // Tampilkan loading
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()));

    print("🎤 ORIGINAL TEXT: '$teks'");
    final preprocessedText =
        VoiceProcessingService.preprocessTextForNumbers(teks);
    print("🔄 PREPROCESSED TEXT: '$preprocessedText'");

    // Tutup loading
    if (mounted) Navigator.of(context).pop();

    // Tampilkan debug info ke user
    if (mounted) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("🔧 DEBUG INFO Preprocessing"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Original: '$teks'"),
                const SizedBox(height: 8),
                Text("Preprocessed: '$preprocessedText'"),
                const SizedBox(height: 8),
                Text("Changed: ${teks != preprocessedText ? 'YES' : 'NO'}"),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("Lanjutkan"),
            )
          ],
        ),
      );
    }

    // Lanjutkan proses setelah debug
    _continueProcessingAfterDebug(preprocessedText);
  }

  Future<void> _continueProcessingAfterDebug(String preprocessedText) async {
    // Tampilkan loading lagi
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()));

    // Preprocessing pembayaran utang/piutang (ini harusnya sudah cukup robust)
    final preprocessedTransaction =
        TransactionProcessingService.handleDebtPaymentPreprocessing(
            preprocessedText, _transaksi); // Gunakan teks yang sudah diproses
    if (preprocessedTransaction != null) {
      _handleBatchNewTransactions([preprocessedTransaction]);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Pembayaran berhasil dicatat oleh sistem!'),
            backgroundColor: Colors.blue));
        _bestSpeechBuffer = '';
        setState(() => _hasilRekaman = '');
      }
      return;
    }

    print("🚀 SENDING TO GEMINI: '$preprocessedText'");
    final result = await GeminiService.sendRequest(
        teks: preprocessedText, // <-- Menggunakan preprocessedText
        transaksi: _transaksi,
        activeMode: _activeMode);

    // Tutup loading
    if (mounted) Navigator.of(context).pop();

    // Tampilkan RAW RESPONSE dari AI — PENTING UNTUK DEBUG
    if (mounted) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("🔧 RAW RESPONSE dari AI"),
          content: SingleChildScrollView(
            child: Text(
              json.encode(result['raw_response']),
              textScaler: const TextScaler.linear(0.8),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("Tutup"),
            )
          ],
        ),
      );
    }

    if (!mounted) return;

    if (result.containsKey('error')) {
      _showErrorDialog("Error dari AI", result['error'],
          rawResponse: json.encode(result['raw_response']));
      setState(() => _hasilRekaman = '');
      return;
    }

    List<Transaction> batchTransactions = [];
    bool actionHandledByAI = false;

    final rawParts = result['parts'];
    if (rawParts is List && rawParts.isNotEmpty) {
      final part = rawParts[0];

      if (_activeMode == 'wawasan') {
        final textResponse =
            part['text'] as String? ?? "Tidak ada jawaban dari AI.";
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
        for (final p in rawParts) {
          if (p is Map && p['text'] is String) {
            actionHandledByAI =
                TransactionProcessingService.handleTextWrappedJson(
                        p['text'], batchTransactions) ||
                    actionHandledByAI;
          } else if (p is Map && p['functionCall'] != null) {
            actionHandledByAI =
                TransactionProcessingService.handleSingleFunctionCall(
                        Map<String, dynamic>.from(p['functionCall']),
                        batchTransactions) ||
                    actionHandledByAI;
          }
        }
      }
    }

    if (actionHandledByAI && batchTransactions.isNotEmpty) {
      _handleBatchNewTransactions(batchTransactions);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                '${batchTransactions.length} transaksi berhasil dicatat oleh AI!'),
            backgroundColor: Colors.green));
      }
    } else if (!actionHandledByAI) {
      // Jika AI gagal memanggil fungsi, coba fallback parser
      final fallbackTransactions =
          TransactionProcessingService.fallbackParser(preprocessedText);
      if (fallbackTransactions.isNotEmpty) {
        _handleBatchNewTransactions(fallbackTransactions);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content:
                  Text('AI gagal, transaksi dicatat oleh sistem cadangan.'),
              backgroundColor: Colors.orange));
        }
      } else {
        _showErrorDialog(
            "Gagal Total", "Sistem tidak dapat memproses perintah Anda.",
            rawResponse: json.encode(result['raw_response']));
      }
    }

    if (mounted) {
      _bestSpeechBuffer = '';
      setState(() => _hasilRekaman = '');
    }
  }

  Widget _buildFilterChips() {
    final filters = ['Semua', 'Pemasukan', 'Pengeluaran', 'Utang', 'Piutang'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters
            .map((filter) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (selected) {
                      if (mounted) setState(() => _selectedFilter = filter);
                    })))
            .toList(),
      ),
    );
  }

  void _navigateToDebtReport() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DebtReportScreen(
          transaksi: _transaksi,
          onUpdate: (updatedTransactions) {
            if (mounted) {
              setState(() {
                _transaksi = updatedTransactions;
                _recalculateDebtStatus();
                final transactionBox = Hive.box<Transaction>('transactions');
                transactionBox.clear();
                transactionBox.addAll(_transaksi);
              });
            }
          },
        ),
      ),
    );
  }

  void _navigateToBudgetScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BudgetScreen(
          budgets: _anggaran,
          transactions: _transaksi,
          onUpdate: (updatedBudgets) {
            if (mounted) {
              setState(() {
                _anggaran = updatedBudgets;
                final budgetBox = Hive.box<Budget>('budgets');
                budgetBox.clear();
                budgetBox.addAll(_anggaran);
              });
            }
          },
        ),
      ),
    );
  }

  void _navigateToReportScreen() async {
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
          activePersona: _personaAktif,
          allExpenseCategories: allExpenseCategories,
        ),
      ),
    );
    if (updatedMapping != null &&
        updatedMapping is Map<String, String> &&
        mounted) {
      setState(() {
        _categoryMapping = updatedMapping;
        Hive.box('settings').put('categoryMapping', updatedMapping);
      });
    }
  }

  void _navigateToFinancialGoalsScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FinancialGoalsScreen(
          goals: _financialGoals,
          onUpdate: (updatedGoals) {
            if (mounted) {
              setState(() {
                _financialGoals = updatedGoals;
                final goalBox = Hive.box<FinancialGoal>('goals');
                goalBox.clear();
                goalBox.addAll(_financialGoals);
              });
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initHiveFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          final List<Transaction> filteredTransaksi = _selectedFilter == 'Semua'
              ? _transaksi
              : _transaksi
                  .where((t) => t.type == _selectedFilter.toLowerCase())
                  .toList();

          return Scaffold(
            appBar: AppBar(
              title: Text('Persona: $_personaAktif'),
              actions: [
                IconButton(
                    icon: const Icon(Icons.inventory_2_outlined),
                    tooltip: 'Anggaran Bulanan',
                    onPressed: _navigateToBudgetScreen),
                IconButton(
                    icon: const Icon(Icons.flag_outlined),
                    tooltip: 'Tujuan Finansial',
                    onPressed: _navigateToFinancialGoalsScreen),
                IconButton(
                    icon: const Icon(Icons.analytics),
                    tooltip: 'Laporan Alokasi',
                    onPressed: _navigateToReportScreen),
                IconButton(
                    icon: const Icon(Icons.share),
                    tooltip: 'Ekspor ke CSV',
                    onPressed: _exportToCsv),
                IconButton(
                    icon: const Icon(Icons.description),
                    tooltip: 'Laporan Utang/Piutang',
                    onPressed: _navigateToDebtReport),
                IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'Tambah Manual',
                    onPressed: () =>
                        _navigateToTransactionForm(transaction: null)),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(children: [
                InputActionButtons(
                    isListening: _isListening,
                    activeMode: _activeMode,
                    onToggleListening: _toggleListening),
                Text(
                    _isListening
                        ? 'Mendengarkan mode "$_activeMode"...'
                        : _hasilRekaman.isNotEmpty
                            ? _hasilRekaman
                            : 'Gunakan tombol di atas untuk input',
                    style: const TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey),
                    textAlign: TextAlign.center),
                const SizedBox(height: 10),
                if (_transaksi.isNotEmpty)
                  TotalsCard(
                      transaksi: _transaksi,
                      onUtangTapped: _navigateToDebtReport,
                      onPiutangTapped: _navigateToDebtReport),
                if (_aiInsightWidget != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(children: [
                      _aiInsightWidget!,
                      TextButton.icon(
                          icon: const Icon(Icons.close, size: 16),
                          label: const Text("Tutup Wawasan"),
                          onPressed: () =>
                              setState(() => _aiInsightWidget = null))
                    ]),
                  ),
                const Divider(height: 20),
                const Text('Riwayat Transaksi',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _buildFilterChips(),
                const SizedBox(height: 10),
                Expanded(
                  child: filteredTransaksi.isEmpty
                      ? const Center(
                          child: Text('Belum ada transaksi untuk filter ini.'))
                      : ListView.builder(
                          itemCount: filteredTransaksi.length,
                          itemBuilder: (ctx, i) {
                            final t = filteredTransaksi[i];
                            return TransactionCard(
                                transaction: t,
                                debtStatus: _debtStatusMap[t.kategori],
                                onTap: () =>
                                    _navigateToTransactionForm(transaction: t),
                                onDelete: () => _deleteTransaction(t.id));
                          },
                        ),
                ),
              ]),
            ),
          );
        } else {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }
}

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final Map<String, double>? debtStatus;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TransactionCard(
      {super.key,
      required this.transaction,
      this.debtStatus,
      required this.onTap,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final formattedDate =
        DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(transaction.timestamp);
    Color color;
    IconData icon;
    switch (transaction.type) {
      case 'pemasukan':
        color = Colors.green;
        icon = Icons.arrow_upward;
        break;
      case 'pengeluaran':
        color = Colors.red;
        icon = Icons.arrow_downward;
        break;
      case 'utang':
        color = Colors.orange;
        icon = Icons.call_received;
        break;
      case 'piutang':
        color = Colors.blue;
        icon = Icons.call_made;
        break;
      default:
        color = Colors.grey;
        icon = Icons.question_mark;
    }
    Widget subtitle;
    bool isThreeLine = false;

    if ((transaction.type == 'utang' || transaction.type == 'piutang') &&
        debtStatus != null) {
      final totalDebtValue = debtStatus!['total'] ?? 0.0;
      final remainingDebt = debtStatus!['remaining'] ?? 0.0;
      final isPaidOff = remainingDebt <= 0;

      subtitle =
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Total Pinjaman: ${formatCurrency.format(totalDebtValue)}'),
        const SizedBox(height: 4),
        if (!isPaidOff)
          Text('Sisa: ${formatCurrency.format(remainingDebt)}',
              style: TextStyle(
                  color:
                      transaction.type == 'utang' ? Colors.orange : Colors.blue,
                  fontWeight: FontWeight.bold))
        else
          const Text('LUNAS',
              style:
                  TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
      ]);
      isThreeLine = true;
    } else {
      subtitle = Text(transaction.deskripsi.isNotEmpty
          ? '${transaction.deskripsi}\n$formattedDate'
          : formattedDate);
      isThreeLine = transaction.deskripsi.isNotEmpty;
    }

    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
          color: Colors.red,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white)),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: color),
          title: Text(transaction.kategori,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: subtitle,
          isThreeLine: isThreeLine,
          trailing: Text(formatCurrency.format(transaction.nominal),
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }
}
