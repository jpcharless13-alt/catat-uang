// lib/screens/catat_screen.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/screens/budget_screen.dart';
import 'package:catat_uang/screens/debt_report_screen.dart';
import 'package:catat_uang/screens/financial_goals_screen.dart';
import 'package:catat_uang/screens/report_screen.dart';
import 'package:catat_uang/screens/settings_screen.dart';
import 'package:catat_uang/screens/transaction_screen.dart';
import 'package:catat_uang/screens/transaction_list_screen.dart';
import 'package:catat_uang/screens/account_list_screen.dart';
import 'package:catat_uang/screens/filter_screen.dart';
import 'package:catat_uang/services/gemini_service.dart';
import 'package:catat_uang/services/voice_processing_service.dart';
import 'package:catat_uang/services/transaction_processing_service.dart';
import 'package:catat_uang/widgets/input_action_buttons.dart';
import 'package:catat_uang/widgets/dashboard_info_card.dart';
import 'package:catat_uang/widgets/combined_summary_card.dart';
import 'package:catat_uang/widgets/persona_info_card.dart';
import 'package:catat_uang/widgets/saldo_aman_card.dart';
import 'package:catat_uang/screens/cek_belanja_screen.dart';
import 'package:catat_uang/screens/saldo_aman_settings_screen.dart';
import 'package:catat_uang/screens/saldo_aman_screen.dart';
import 'package:catat_uang/services/auth_service.dart';
import 'package:catat_uang/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/account_model.dart';
import '../models/debt_loan_model.dart';
import '../models/recurring_transaction_model.dart';
import '../models/category_model.dart';
import '../models/feedback_entry_model.dart';
import '../widgets/bottom_nav_with_fab.dart';
import 'onboarding/category_onboarding_sheet.dart';
import 'onboarding/account_onboarding_sheet.dart';

part 'catat/voice_input_handler.dart';
part 'catat/transaction_processor.dart';
part 'catat/data_storage_manager.dart';
part 'catat/navigation_manager.dart';
part 'catat/transaction_history_widget.dart';

class CatatScreen extends StatefulWidget {
  const CatatScreen({super.key});
  @override
  State<CatatScreen> createState() => _CatatScreenState();
}

class _CatatScreenState extends State<CatatScreen> {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _hasilRekaman = '';
  String _bestSpeechBuffer = '';
  List<Transaction> _transaksi = [];
  List<Budget> _anggaran = [];
  List<FinancialGoal> _financialGoals = [];
  List<Account> _accounts = [];
  List<DebtLoan> _debtLoans = [];
  // PERBAIKAN DI SINI: Variabel yang tidak terpakai dihapus
  // List<RecurringTransaction> _recurringTransactions = [];
  List<Category> _categories = [];
  bool _isListening = false;
  String _selectedFilter = 'Semua';
  Widget? _aiInsightWidget;
  String _activeMode = 'catat';
  Map<String, String> _categoryMapping = {};
  String? _defaultAccountId;
  String? _defaultIncomeAccountId;
  String _selectedCategoryFilter = 'Semua Kategori';
  String _selectedDateFilterPreset = 'Bulan ini';
  DateTime? _startDateFilter;
  DateTime? _endDateFilter;
  Map<String, Map<String, double>> _debtStatusMap = {};
  late Future<void> _initHiveFuture;

  String _personaAktif = 'Gaya Hidup Kekinian';

  // Bottom navigation state
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _initHiveFuture = initHive().then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {});
        _loadPersonaAndShowOnboarding();
      });
    });
    initSpeech();
  }

  Future<void> _loadPersonaAndShowOnboarding() async {
    final settingsBox = Hive.box('settings');


    final bool hasCompletedCategoryOnboarding =
        settingsBox.get('hasCompletedCategoryOnboarding', defaultValue: false);
    if (!hasCompletedCategoryOnboarding && _categories.isEmpty && mounted) {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => const CategoryOnboardingSheet(),
      );
      await initHive();
      setState(() {});
    }

    final bool hasCompletedAccountOnboarding =
        settingsBox.get('hasCompletedAccountOnboarding', defaultValue: false);
    if (!hasCompletedAccountOnboarding && _accounts.isEmpty && mounted) {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => const AccountOnboardingSheet(),
      );
      await initHive();
      setState(() {});
    }
  }

  void _recalculateDebtStatus() {
    final newDebtStatusMap = <String, Map<String, double>>{};
    for (var dl in _debtLoans) {
      final remaining = dl.jumlahPokok - dl.jumlahTerbayar;
      newDebtStatusMap[dl.namaPihak] = {
        'total': dl.jumlahPokok,
        'paid': dl.jumlahTerbayar,
        'remaining': remaining,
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

  Future<void> _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(
        start: _startDateFilter ??
            DateTime.now().subtract(const Duration(days: 7)),
        end: _endDateFilter ?? DateTime.now(),
      ),
    );
    if (picked != null) {
      setState(() {
        _startDateFilter = picked.start;
        _endDateFilter = picked.end;
      });
    }
  }

  List<Transaction> _getFilteredTransactions() {
    List<Transaction> transactions = List.from(_transaksi);
    if (_selectedFilter != 'Semua') {
      transactions = transactions
          .where((t) => t.type == _selectedFilter.toLowerCase())
          .toList();
    }
    if (_selectedCategoryFilter != 'Semua Kategori') {
      transactions = transactions
          .where((t) => t.kategori == _selectedCategoryFilter)
          .toList();
    }
    final now = DateTime.now();
    DateTime startDate, endDate;
    switch (_selectedDateFilterPreset) {
      case 'Hari ini':
        startDate = DateTime(now.year, now.month, now.day);
        endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case 'Bulan ini':
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
      case 'Tahun ini':
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31, 23, 59, 59);
        break;
      case 'Pilih Rentang...':
        startDate = _startDateFilter ?? DateTime(2000);
        endDate = _endDateFilter != null
            ? DateTime(_endDateFilter!.year, _endDateFilter!.month,
                _endDateFilter!.day, 23, 59, 59)
            : DateTime(2200);
        break;
      default:
        return transactions;
    }
    transactions = transactions.where((t) {
      return !t.timestamp.isBefore(startDate) && !t.timestamp.isAfter(endDate);
    }).toList();
    return transactions;
  }

  void navigateToSettingsScreen() async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
    await initHive();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initHiveFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return Scaffold(
            body: _buildCurrentPage(),
            bottomNavigationBar: BottomNavWithFab(
              currentIndex: _selectedIndex,
              onTap: (index) {
                if (index == 2) return; // FAB index, handled separately
                setState(() => _selectedIndex = index);
              },
              onFabTap: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const TransactionScreen(
                      initialType: 'pengeluaran',
                    ),
                  ),
                );
                if (result != null && mounted) {
                  setState(() {});
                }
              },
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

  /// Build halaman sesuai tab yang dipilih.
  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildCatatPage();
      case 1:
        return const TransactionListScreen();
      case 3:
        final allExpenseCategories = _transaksi
            .where((t) => t.type == 'pengeluaran')
            .map((t) => t.kategori)
            .toSet()
            .toList();
        return ReportScreen(
          transactions: _transaksi,
          categoryMapping: _categoryMapping,
          activePersona: _personaAktif,
          allExpenseCategories: allExpenseCategories,
          categories: _categories,
        );
      case 4:
        return const SettingsScreen();
      default:
        return _buildCatatPage();
    }
  }

  /// Page utama: Catat (voice input + summary + history).
  Widget _buildCatatPage() {
    final List<Transaction> filteredTransaksi = _getFilteredTransactions();
    final String? personaName =
        Hive.box('settings').get('user_persona_confirmed');
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final pemasukanBulanIniList = _transaksi
        .where((t) =>
            t.type == 'pemasukan' && t.timestamp.isAfter(startOfMonth))
        .toList();
    final pemasukanBulanIni =
        pemasukanBulanIniList.fold(0.0, (sum, item) => sum + item.nominal);
    final pengeluaranBulanIniList = _transaksi
        .where((t) =>
            t.type == 'pengeluaran' && t.timestamp.isAfter(startOfMonth))
        .toList();
    final pengeluaranBulanIni =
        pengeluaranBulanIniList.fold(0.0, (sum, item) => sum + item.nominal);
    final saldoDompetku =
        _accounts.fold(0.0, (sum, account) => sum + account.saldoSaatIni);
    double sisaUtang = _debtLoans
        .where((dl) => dl.tipe == 'utang')
        .fold(0.0, (sum, dl) => sum + (dl.jumlahPokok - dl.jumlahTerbayar));
    double sisaPiutang = _debtLoans
        .where((dl) => dl.tipe == 'piutang')
        .fold(0.0, (sum, dl) => sum + (dl.jumlahPokok - dl.jumlahTerbayar));
    final totalUangKu = saldoDompetku + sisaPiutang - sisaUtang;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat Uang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined),
            tooltip: 'Filter',
            onPressed: () async {
              final result =
                  await Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => FilterScreen(
                  selectedCategory: _selectedCategoryFilter,
                  selectedDatePreset: _selectedDateFilterPreset,
                  startDate: _startDateFilter,
                  endDate: _endDateFilter,
                  allCategories:
                      _categories.map((c) => c.namaKategori).toList(),
                ),
              ));
              if (result is Map && mounted) {
                setState(() {
                  _selectedCategoryFilter =
                      (result['selectedCategory'] as String?) ??
                          _selectedCategoryFilter;
                  _selectedDateFilterPreset =
                      (result['selectedDatePreset'] as String?) ??
                          _selectedDateFilterPreset;
                  final startIso = result['startDate'] as String?;
                  final endIso = result['endDate'] as String?;
                  _startDateFilter = startIso != null
                      ? DateTime.tryParse(startIso)
                      : _startDateFilter;
                  _endDateFilter = endIso != null
                      ? DateTime.tryParse(endIso)
                      : _endDateFilter;
                });
              }
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'add_manual':
                  if (await navigateToTransactionForm(transaction: null)) {
                    setState(() {});
                  }
                  break;
                case 'accounts':
                  await navigateToAccountList();
                  setState(() {});
                  break;
                case 'budgets':
                  await navigateToBudgetScreen();
                  setState(() {});
                  break;
                case 'goals':
                  await navigateToFinancialGoalsScreen();
                  setState(() {});
                  break;
                case 'reports':
                  await navigateToReportScreen();
                  setState(() {});
                  break;
                case 'debt_reports':
                  await navigateToDebtReport();
                  setState(() {});
                  break;
                case 'export':
                  await exportToCsv();
                  break;
                case 'settings':
                  navigateToSettingsScreen();
                  break;
                case 'saldo_aman':
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const SaldoAmanScreen()),
                  );
                  setState(() {});
                  break;
                case 'logout':
                  await AuthService.logout();
                  if (!mounted) return;
                  Navigator.of(context).pushReplacementNamed('/login');
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                  value: 'add_manual', child: Text('Tambah Manual')),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                  value: 'accounts', child: Text('Daftar Akun')),
              const PopupMenuItem<String>(
                  value: 'budgets', child: Text('Anggaran Bulanan')),
              const PopupMenuItem<String>(
                  value: 'goals', child: Text('Tujuan Finansial')),
              const PopupMenuItem<String>(
                  value: 'saldo_aman', child: Text('Saldo Aman')),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                  value: 'reports', child: Text('Laporan Alokasi')),
              const PopupMenuItem<String>(
                  value: 'debt_reports',
                  child: Text('Laporan Utang/Piutang')),
              const PopupMenuItem<String>(
                  value: 'export', child: Text('Ekspor ke CSV')),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                  value: 'settings', child: Text('Pengaturan')),
              const PopupMenuItem<String>(
                  value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (personaName != null)
            PersonaInfoCard(personaName: personaName),
          InputActionButtons(
            isListening: _isListening,
            activeMode: _activeMode,
            onToggleListening: toggleListening,
          ),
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
          const SizedBox(height: 16),
          DashboardInfoCard(
            title: "Saldo Dompetku",
            amount: saldoDompetku,
            title2: "Total Uang Ku",
            amount2: totalUangKu,
            icon: Icons.account_balance_wallet,
            iconColor: Colors.blue.shade700,
            onTap: () async {
              await navigateToFilteredList();
              setState(() {});
            },
          ),
          const SizedBox(height: 8),
          CombinedSummaryCard(
            title: "Pemasukan & Pengeluaran (Bulan Ini)",
            icon: Icons.import_export,
            iconColor: Colors.purple,
            amount1: pemasukanBulanIni,
            color1: Colors.green,
            amount2: pengeluaranBulanIni,
            color2: Colors.red,
            onTap: () async {
              await navigateToFilteredList();
              setState(() {});
            },
            onAdd: () async {
              if (await navigateToTransactionForm()) {
                setState(() {});
              }
            },
          ),
          const SizedBox(height: 8),
          CombinedSummaryCard(
            title: "Utang & Piutang",
            icon: Icons.swap_horiz,
            iconColor: Colors.orange.shade800,
            amount1: sisaUtang,
            color1: Colors.orange,
            amount2: sisaPiutang,
            color2: Colors.blue,
            onTap: () async {
              await navigateToDebtReport();
              setState(() {});
            },
          ),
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
          // Saldo Aman Card
          SaldoAmanCard(
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CekBelanjaScreen()),
              );
            },
            onSettingsTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const SaldoAmanSettingsScreen()),
              );
              setState(() {});
            },
          ),
          const SizedBox(height: 8),

          const Divider(height: 32),
          const Text('Riwayat Transaksi',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          // Advanced filter UI (kategori + periode tanggal)
          buildAdvancedFilters(),
          const SizedBox(height: 10),
          buildFilterChips(),
          const SizedBox(height: 10),
          buildTransactionList(filteredTransaksi),
        ],
      ),
    );
  }
}
