// lib/screens/statistics_screen.dart
// Statistics / Analytics — Vibrant Trust Design System

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/category_model.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/screens/transaction_list_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryBreakdown {
  final String name;
  final double amount;
  final double percentage;
  final Color color;

  const _CategoryBreakdown({
    required this.name,
    required this.amount,
    required this.percentage,
    required this.color,
  });
}

/// Spec-mandated palette: status-critical, status-caution, primary-container, outline-variant
const List<Color> _chartColors = [
  AppTokens.statusCritical,
  AppTokens.statusCaution,
  AppTokens.primaryContainer,
  AppTokens.outlineVariant,
];

/// Map category name to the spec color.
Color _colorForCategory(String name, int index) {
  final lower = name.toLowerCase();
  if (lower.contains('makan')) return AppTokens.statusCritical;
  if (lower.contains('transport')) return AppTokens.statusCaution;
  if (lower.contains('nongkrong')) return AppTokens.primaryContainer;
  return _chartColors[index % _chartColors.length];
}

/// Pick an icon for a category.
IconData _iconForCategory(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('makan')) return Icons.fastfood_rounded;
  if (lower.contains('transport')) return Icons.directions_car_rounded;
  if (lower.contains('nongkrong')) return Icons.local_cafe_rounded;
  if (lower.contains('belanja')) return Icons.shopping_bag_rounded;
  if (lower.contains('hiburan')) return Icons.movie_rounded;
  if (lower.contains('gaji')) return Icons.work_rounded;
  if (lower.contains('investasi')) return Icons.trending_up_rounded;
  if (lower.contains('listrik') || lower.contains('tagihan')) return Icons.bolt_rounded;
  if (lower.contains('kesehatan')) return Icons.local_hospital_rounded;
  if (lower.contains('pendidikan')) return Icons.school_rounded;
  return Icons.category_rounded;
}

/// Coffee-themed asset icon path for a category (consistent with other screens).
String _iconPathForCategory(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('makan')) return 'assets/coffee/icons/kategori/makanan.png';
  if (lower.contains('transport')) return 'assets/coffee/icons/kategori/transportasi.png';
  if (lower.contains('nongkrong')) return 'assets/coffee/icons/kategori/nongkrong.png';
  if (lower.contains('belanja')) return 'assets/coffee/icons/kategori/belanja-online.png';
  if (lower.contains('hiburan')) return 'assets/coffee/icons/kategori/hiburan.png';
  if (lower.contains('gaji') || lower.contains('omzet')) return 'assets/coffee/icons/kategori/omzet.png';
  if (lower.contains('investasi')) return 'assets/coffee/icons/akun/investasi.png';
  if (lower.contains('listrik') || lower.contains('tagihan')) return 'assets/coffee/icons/kategori/tagihan.png';
  if (lower.contains('kesehatan')) return 'assets/coffee/icons/kategori/kesehatan.png';
  if (lower.contains('kopi') || lower.contains('minum')) return 'assets/coffee/icons/kategori/kopi-minuman.png';
  if (lower.contains('bahan')) return 'assets/coffee/icons/kategori/bahan-baku.png';
  return 'assets/coffee/icons/kategori/makanan.png';
}

// ─────────────────────────────────────────────────────────────────────────────
// Trend filter
// ─────────────────────────────────────────────────────────────────────────────

enum TrendFilter { harian, mingguan, bulanan, tahunan }

class _TrendPoint {
  final double income;
  final double expense;
  final String label;
  const _TrendPoint({required this.income, required this.expense, required this.label});
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab definitions
// ─────────────────────────────────────────────────────────────────────────────

class _TabDef {
  final String label;
  final IconData icon;
  const _TabDef(this.label, this.icon);
}

const _tabs = [
  _TabDef('Pengeluaran', Icons.arrow_downward_rounded),
  _TabDef('Pemasukan', Icons.arrow_upward_rounded),
  _TabDef('Member', Icons.group_rounded),
  _TabDef('Akun', Icons.account_balance_rounded),
  _TabDef('Trend', Icons.show_chart_rounded),
];

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  int _selectedTab = 0;
  TrendFilter _trendFilter = TrendFilter.mingguan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.backgroundFaint,
      body: CustomScrollView(
        slivers: [
          // ─── Sticky AppBar ───
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTokens.surface,
            shadowColor: const Color(0xFF000000).withAlpha(15),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'Catat Uang',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTokens.primary,
              ),
            ),
          ),

          // ─── Body (listens to transactions + categories + accounts) ───
          SliverToBoxAdapter(
            child: ValueListenableBuilder<Box<Transaction>>(
              valueListenable: Hive.box<Transaction>('transactions').listenable(),
              builder: (context, txnBox, _) {
                return ValueListenableBuilder<Box<Category>>(
                  valueListenable: Hive.box<Category>('categories').listenable(),
                  builder: (context, catBox, __) {
                    return ValueListenableBuilder<Box<Account>>(
                      valueListenable: Hive.box<Account>('accounts').listenable(),
                      builder: (context, accBox, ___) {
                        return _buildBody(txnBox.values.toList(), accBox.values.toList());
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Body ─────────────────────────────────────────────────────────────────

  Widget _buildBody(List<Transaction> transactions, List<Account> accounts) {
    // Filter to current month
    final monthTxns = transactions.where((t) =>
        t.timestamp.year == _currentMonth.year &&
        t.timestamp.month == _currentMonth.month).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.containerMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppTokens.stackGap),

          // Month selector
          _buildMonthSelector(),
          const SizedBox(height: AppTokens.stackGap),

          // Tabs
          _buildTabs(),
          const SizedBox(height: AppTokens.stackGap),

          // Tab content
          if (_selectedTab == 0 || _selectedTab == 1)
            _buildCategoryTab(monthTxns)
          else if (_selectedTab == 2)
            _buildMemberTab()
          else if (_selectedTab == 3)
            _buildAkunTab(accounts)
          else if (_selectedTab == 4)
            _buildTrendTab(transactions),

          // Bottom padding
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ─── Category Tab (Pengeluaran / Pemasukan) ─────────────────────────────

  Widget _buildCategoryTab(List<Transaction> monthTxns) {
    final isExpense = _selectedTab == 0;
    final filtered = monthTxns.where((t) =>
        isExpense ? t.type == 'pengeluaran' : t.type == 'pemasukan').toList();

    // Group by category
    final Map<String, double> grouped = {};
    for (final t in filtered) {
      grouped[t.kategori] = (grouped[t.kategori] ?? 0) + t.nominal;
    }
    final totalAmount = grouped.values.fold<double>(0, (s, v) => s + v);

    // Sort descending
    final entries = grouped.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Build breakdown list with colors
    final breakdowns = <_CategoryBreakdown>[];
    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      final pct = totalAmount > 0 ? (e.value / totalAmount * 100) : 0.0;
      breakdowns.add(_CategoryBreakdown(
        name: e.key.isEmpty ? 'Lainnya' : e.key,
        amount: e.value,
        percentage: pct,
        color: _colorForCategory(e.key, i),
      ));
    }

    return Column(
      children: [
        _buildDonutCard(totalAmount, breakdowns),
        const SizedBox(height: AppTokens.stackGap),
        _buildBreakdownList(breakdowns),
      ],
    );
  }

  // ─── Member Tab ─────────────────────────────────────────────────────────

  Widget _buildMemberTab() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        children: [
          Icon(
            Icons.group_outlined,
            size: 64,
            color: AppTokens.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada data member',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fitur member akan segera hadir.\nPantau terus ya!',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 14,
              color: AppTokens.outline,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Akun Tab ──────────────────────────────────────────────────────────

  Widget _buildAkunTab(List<Account> accounts) {
    final activeAccounts = accounts.where((a) => a.isActive).toList();
    if (activeAccounts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        decoration: BoxDecoration(
          color: AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          boxShadow: AppTokens.cardShadow,
        ),
        child: Column(
          children: [
            Image.asset(
              'assets/coffee/grafik/empty-state.png',
              width: 100,
              height: 100,
            ),
            const SizedBox(height: 12),
            Text(
              'Belum ada akun',
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 16,
                color: AppTokens.outline,
              ),
            ),
          ],
        ),
      );
    }

    final totalBalance = activeAccounts.fold(0.0, (s, a) => s + a.saldoSaatIni.abs());

    // Build account breakdown with colors
    final accountColors = [
      AppTokens.statusCritical,
      AppTokens.statusCaution,
      AppTokens.primaryContainer,
      AppTokens.outlineVariant,
      AppTokens.statusSafe,
      AppTokens.tertiaryContainer,
    ];

    final breakdowns = <_CategoryBreakdown>[];
    for (var i = 0; i < activeAccounts.length; i++) {
      final a = activeAccounts[i];
      final pct = totalBalance > 0 ? (a.saldoSaatIni.abs() / totalBalance * 100) : 0.0;
      breakdowns.add(_CategoryBreakdown(
        name: a.namaAkun,
        amount: a.saldoSaatIni,
        percentage: pct,
        color: accountColors[i % accountColors.length],
      ));
    }

    return Column(
      children: [
        _buildDonutCard(totalBalance, breakdowns),
        const SizedBox(height: AppTokens.stackGap),
        // Account breakdown list
        ...List.generate(breakdowns.length, (i) {
          final b = breakdowns[i];
          final account = activeAccounts[i];
          final isNegative = account.saldoSaatIni < 0;
          return Padding(
            padding: EdgeInsets.only(bottom: i < breakdowns.length - 1 ? 12.0 : 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTokens.cardPadding),
              decoration: BoxDecoration(
                color: AppTokens.surfaceWhite,
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                boxShadow: AppTokens.cardShadow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: b.color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppTokens.onPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.name,
                          style: TextStyle(fontFamily: 'Hanken Grotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTokens.onSurface,
                          ),
                        ),
                        Text(
                          account.tipeAkun.toUpperCase(),
                          style: TextStyle(fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            color: AppTokens.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${b.percentage.toStringAsFixed(1)}%',
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(account.saldoSaatIni),
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isNegative ? AppTokens.statusCritical : AppTokens.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ─── Trend Tab ─────────────────────────────────────────────────────────

  Widget _buildTrendTab(List<Transaction> allTransactions) {
    final trendData = _calculateTrendData(allTransactions);
    final subtitle = _getTrendSubtitle();

    return Column(
      children: [
        // Chart card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.cardPadding),
          decoration: BoxDecoration(
            color: AppTokens.surfaceWhite,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            boxShadow: AppTokens.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tren Keuangan',
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 14,
                  color: AppTokens.outline,
                ),
              ),
              const SizedBox(height: 16),
              // Filter chips
              _buildTrendFilterChips(),
              const SizedBox(height: 24),
              // Line chart
              SizedBox(
                height: 220,
                child: trendData.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada data',
                          style: TextStyle(fontFamily: 'Hanken Grotesk',
                            fontSize: 14,
                            color: AppTokens.outline,
                          ),
                        ),
                      )
                    : CustomPaint(
                        size: Size.infinite,
                        painter: LineChartPainter(
                          incomePoints: trendData.map((d) => d.income).toList(),
                          expensePoints: trendData.map((d) => d.expense).toList(),
                          labels: trendData.map((d) => d.label).toList(),
                          incomeColor: AppTokens.statusSafe,
                          expenseColor: AppTokens.statusCritical,
                          gridColor: AppTokens.outlineVariant.withAlpha(100),
                          labelColor: AppTokens.outline,
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 12, height: 3, decoration: BoxDecoration(color: AppTokens.statusSafe, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 6),
                  Text('Pemasukan', style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11, color: AppTokens.outline)),
                  const SizedBox(width: 20),
                  Container(width: 12, height: 3, decoration: BoxDecoration(color: AppTokens.statusCritical, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 6),
                  Text('Pengeluaran', style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11, color: AppTokens.outline)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.stackGap),
        // Detail cards
        ..._buildTrendSummaryCards(trendData),
      ],
    );
  }

  Widget _buildTrendFilterChips() {
    final filters = [
      ('Harian', TrendFilter.harian),
      ('Mingguan', TrendFilter.mingguan),
      ('Bulanan', TrendFilter.bulanan),
      ('Tahunan', TrendFilter.tahunan),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final active = _trendFilter == f.$2;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _trendFilter = f.$2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: active ? AppTokens.primary : AppTokens.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  border: active
                      ? null
                      : Border.all(color: AppTokens.outlineVariant, width: 1),
                ),
                child: Text(
                  f.$1,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? AppTokens.onPrimary : AppTokens.onSurfaceVariant,
                    letterSpacing: 0.05,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _getTrendSubtitle() {
    switch (_trendFilter) {
      case TrendFilter.harian:
        return '7 hari terakhir';
      case TrendFilter.mingguan:
        return DateFormat('MMMM yyyy', 'id_ID').format(_currentMonth);
      case TrendFilter.bulanan:
        return 'Tahun ${_currentMonth.year}';
      case TrendFilter.tahunan:
        return '5 tahun terakhir';
    }
  }

  List<_TrendPoint> _calculateTrendData(List<Transaction> allTransactions) {
    final now = DateTime.now();

    switch (_trendFilter) {
      case TrendFilter.harian:
        return List.generate(7, (i) {
          final day = DateTime(now.year, now.month, now.day - 6 + i);
          final dayStart = DateTime(day.year, day.month, day.day);
          final dayEnd = DateTime(day.year, day.month, day.day, 23, 59, 59);
          final dayTxns = allTransactions.where((t) =>
              !t.timestamp.isBefore(dayStart) &&
              !t.timestamp.isAfter(dayEnd)).toList();
          return _TrendPoint(
            income: dayTxns.where((t) => t.type == 'pemasukan').fold(0.0, (s, t) => s + t.nominal),
            expense: dayTxns.where((t) => t.type == 'pengeluaran').fold(0.0, (s, t) => s + t.nominal),
            label: DateFormat('dd/MM').format(day),
          );
        });

      case TrendFilter.mingguan:
        final year = _currentMonth.year;
        final month = _currentMonth.month;
        final daysInMonth = DateTime(year, month + 1, 0).day;
        final weekCount = (daysInMonth / 7).ceil();
        return List.generate(weekCount, (i) {
          final startDay = i * 7 + 1;
          final endDay = ((i + 1) * 7).clamp(1, daysInMonth);
          final weekStart = DateTime(year, month, startDay);
          final weekEnd = DateTime(year, month, endDay, 23, 59, 59);
          final weekTxns = allTransactions.where((t) =>
              !t.timestamp.isBefore(weekStart) &&
              !t.timestamp.isAfter(weekEnd)).toList();
          return _TrendPoint(
            income: weekTxns.where((t) => t.type == 'pemasukan').fold(0.0, (s, t) => s + t.nominal),
            expense: weekTxns.where((t) => t.type == 'pengeluaran').fold(0.0, (s, t) => s + t.nominal),
            label: 'M${i + 1}',
          );
        });

      case TrendFilter.bulanan:
        return List.generate(12, (i) {
          final m = i + 1;
          final monthStart = DateTime(_currentMonth.year, m, 1);
          final monthEnd = DateTime(_currentMonth.year, m + 1, 0, 23, 59, 59);
          final monthTxns = allTransactions.where((t) =>
              !t.timestamp.isBefore(monthStart) &&
              !t.timestamp.isAfter(monthEnd)).toList();
          return _TrendPoint(
            income: monthTxns.where((t) => t.type == 'pemasukan').fold(0.0, (s, t) => s + t.nominal),
            expense: monthTxns.where((t) => t.type == 'pengeluaran').fold(0.0, (s, t) => s + t.nominal),
            label: DateFormat('MMM', 'id_ID').format(monthStart),
          );
        });

      case TrendFilter.tahunan:
        final currentYear = now.year;
        return List.generate(5, (i) {
          final y = currentYear - 4 + i;
          final yearStart = DateTime(y, 1, 1);
          final yearEnd = DateTime(y, 12, 31, 23, 59, 59);
          final yearTxns = allTransactions.where((t) =>
              !t.timestamp.isBefore(yearStart) &&
              !t.timestamp.isAfter(yearEnd)).toList();
          return _TrendPoint(
            income: yearTxns.where((t) => t.type == 'pemasukan').fold(0.0, (s, t) => s + t.nominal),
            expense: yearTxns.where((t) => t.type == 'pengeluaran').fold(0.0, (s, t) => s + t.nominal),
            label: y.toString(),
          );
        });
    }
  }

  List<Widget> _buildTrendSummaryCards(List<_TrendPoint> trendData) {
    if (trendData.isEmpty) return [];
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return List.generate(trendData.length, (i) {
      final d = trendData[i];
      return Padding(
        padding: EdgeInsets.only(bottom: i < trendData.length - 1 ? 8.0 : 0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTokens.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          child: Row(
            children: [
              Text(
                d.label,
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                '+${currency.format(d.income)}',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  color: AppTokens.statusSafe,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '-${currency.format(d.expense)}',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  color: AppTokens.statusCritical,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ─── Month Selector ───────────────────────────────────────────────────────

  Widget _buildMonthSelector() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          boxShadow: AppTokens.cardShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ChevronBtn(
              icon: Icons.chevron_left_rounded,
              onTap: () => setState(() {
                _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
              }),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _pickMonth,
              child: Text(
                DateFormat.yMMMM('id_ID').format(_currentMonth),
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _ChevronBtn(
              icon: Icons.chevron_right_rounded,
              onTap: () => setState(() {
                _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _currentMonth,
      firstDate: DateTime(2020, 1),
      lastDate: DateTime(2035, 12),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() => _currentMonth = DateTime(picked.year, picked.month, 1));
    }
  }

  // ─── Stats Tabs ───────────────────────────────────────────────────────────

  Widget _buildTabs() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final tab = _tabs[i];
          final active = i == _selectedTab;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? AppTokens.primary : AppTokens.surfaceWhite,
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                border: active
                    ? null
                    : Border.all(color: AppTokens.outlineVariant, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    tab.icon,
                    size: 18,
                    color: active ? AppTokens.onPrimary : AppTokens.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    tab.label,
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? AppTokens.onPrimary : AppTokens.onSurfaceVariant,
                      letterSpacing: 0.05,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Donut Chart Card ─────────────────────────────────────────────────────

  Widget _buildDonutCard(double total, List<_CategoryBreakdown> breakdowns) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        children: [
          // Donut with center label
          SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(
              painter: DonutChartPainter(
                segments: breakdowns.map((b) => b.percentage).toList(),
                colors: breakdowns.map((b) => b.color).toList(),
                strokeWidth: 28,
                gapAngle: 0.05,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Rp',
                      style: TextStyle(fontFamily: 'JetBrains Mono',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTokens.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatShort(total),
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.stackGap),

          // Legend: colored dots + uppercase category names
          if (breakdowns.isNotEmpty)
            Wrap(
              spacing: 16,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: breakdowns.map((b) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: b.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      b.name.toUpperCase(),
                      style: TextStyle(fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppTokens.onSurfaceVariant,
                        letterSpacing: 0.05,
                      ),
                    ),
                  ],
                );
              }).toList(),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Belum ada data',
                style: AppTypography.bodyMd.copyWith(color: AppTokens.outline),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Category Breakdown List ──────────────────────────────────────────────

  Widget _buildBreakdownList(List<_CategoryBreakdown> breakdowns) {
    if (breakdowns.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        decoration: BoxDecoration(
          color: AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          boxShadow: AppTokens.cardShadow,
        ),
        child: Center(
          child: Text(
            'Belum ada transaksi bulan ini',
            style: AppTypography.bodyMd.copyWith(color: AppTokens.outline),
          ),
        ),
      );
    }

    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kategori ${_selectedTab == 0 ? "Pengeluaran" : "Pemasukan"}',
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppTokens.onSurface,
          ),
        ),
        const SizedBox(height: AppTokens.stackGap),
        ...List.generate(breakdowns.length, (i) {
          final b = breakdowns[i];
          return Padding(
            padding: EdgeInsets.only(
              bottom: i < breakdowns.length - 1 ? 12.0 : 0,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTokens.cardPadding),
              decoration: BoxDecoration(
                color: AppTokens.surfaceWhite,
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                boxShadow: AppTokens.cardShadow,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Filled colored circle icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: b.color,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Image.asset(
                            _iconPathForCategory(b.name),
                            width: 24,
                            height: 24,
                            color: AppTokens.onPrimary,
                            colorBlendMode: BlendMode.srcIn,
                            errorBuilder: (_, __, ___) => Icon(
                              _iconForCategory(b.name),
                              color: AppTokens.onPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Category name
                      Expanded(
                        child: Text(
                          b.name,
                          style: TextStyle(fontFamily: 'Hanken Grotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTokens.onSurface,
                          ),
                        ),
                      ),

                      // Percentage
                      Text(
                        '${b.percentage.toStringAsFixed(1)}%',
                        style: TextStyle(fontFamily: 'JetBrains Mono',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Amount
                      Text(
                        currency.format(b.amount),
                        style: TextStyle(fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                    child: LinearProgressIndicator(
                      value: b.percentage / 100,
                      minHeight: 8,
                      backgroundColor: AppTokens.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation<Color>(b.color),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  String _formatShort(double v) {
    if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(1)}M';
    if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}jt';
    if (v >= 1e3) return NumberFormat('#,##0', 'id_ID').format(v);
    return v.toInt().toString();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Chevron button
// ─────────────────────────────────────────────────────────────────────────────

class _ChevronBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ChevronBtn({required this.icon, required this.onTap});

  @override
  State<_ChevronBtn> createState() => _ChevronBtnState();
}

class _ChevronBtnState extends State<_ChevronBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _hovered
                ? AppTokens.surfaceContainerHigh
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon,
            size: 22,
            color: AppTokens.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DonutChartPainter — CustomPaint ring chart
// ─────────────────────────────────────────────────────────────────────────────

class DonutChartPainter extends CustomPainter {
  /// Segment sizes as percentages (0-100).
  final List<double> segments;

  /// Color per segment.
  final List<Color> colors;

  /// Ring thickness.
  final double strokeWidth;

  /// Radians gap between segments.
  final double gapAngle;

  DonutChartPainter({
    required this.segments,
    required this.colors,
    this.strokeWidth = 28.0,
    this.gapAngle = 0.05,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;

    final totalPercent = segments.fold<double>(0, (s, v) => s + v);
    if (totalPercent <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Reserve gap radians for each segment
    final totalGap = gapAngle * segments.length;
    final availableAngle = 2 * math.pi - totalGap;

    double startAngle = -math.pi / 2; // 12 o'clock

    for (var i = 0; i < segments.length; i++) {
      final sweepAngle = (segments[i] / totalPercent) * availableAngle;
      if (sweepAngle <= 0) {
        startAngle += gapAngle;
        continue;
      }

      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) {
    if (oldDelegate.segments.length != segments.length) return true;
    for (var i = 0; i < segments.length; i++) {
      if (oldDelegate.segments[i] != segments[i]) return true;
    }
    if (oldDelegate.colors.length != colors.length) return true;
    for (var i = 0; i < colors.length; i++) {
      if (oldDelegate.colors[i] != colors[i]) return true;
    }
    return oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.gapAngle != gapAngle;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LineChartPainter — CustomPaint smooth line chart with dots
// ─────────────────────────────────────────────────────────────────────────────

class LineChartPainter extends CustomPainter {
  final List<double> incomePoints;
  final List<double> expensePoints;
  final List<String> labels;
  final Color incomeColor;
  final Color expenseColor;
  final Color gridColor;
  final Color labelColor;

  LineChartPainter({
    required this.incomePoints,
    required this.expensePoints,
    required this.labels,
    required this.incomeColor,
    required this.expenseColor,
    required this.gridColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (incomePoints.isEmpty) return;

    const leftPadding = 52.0;
    const bottomPadding = 28.0;
    const topPadding = 12.0;
    const rightPadding = 12.0;

    final chartRect = Rect.fromLTWH(
      leftPadding,
      topPadding,
      size.width - leftPadding - rightPadding,
      size.height - topPadding - bottomPadding,
    );

    // Find max value across both datasets
    final allValues = [...incomePoints, ...expensePoints];
    final rawMax = allValues.reduce(math.max);
    final niceMax = _niceMax(rawMax);
    if (niceMax <= 0) return;

    final pointCount = labels.length;
    if (pointCount < 2) return;

    // ── Grid lines + Y-axis labels ──
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    const gridCount = 4;
    for (var i = 0; i <= gridCount; i++) {
      final y = chartRect.top + chartRect.height * (1 - i / gridCount);
      // Dashed grid line
      _drawDashedLine(canvas, Offset(chartRect.left, y), Offset(chartRect.right, y), gridPaint);
      // Y-axis label
      final value = niceMax * i / gridCount;
      final label = _formatYLabel(value);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 9, color: labelColor),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(chartRect.left - tp.width - 6, y - tp.height / 2));
    }

    // ── X-axis labels ──
    for (var i = 0; i < pointCount; i++) {
      final x = chartRect.left + chartRect.width * i / (pointCount - 1);
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 9, color: labelColor),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, chartRect.bottom + 6));
    }

    // ── Helper: data point → pixel coordinate ──
    Offset toPixel(int index, double value) {
      final x = chartRect.left + chartRect.width * index / (pointCount - 1);
      final y = chartRect.top + chartRect.height * (1 - value / niceMax);
      return Offset(x, y.clamp(chartRect.top, chartRect.bottom));
    }

    // ── Draw a smooth line with gradient fill and dots ──
    void drawLine(List<double> points, Color color) {
      final offsets = List.generate(points.length, (i) => toPixel(i, points[i]));

      // Build smooth cubic bezier path
      final linePath = Path()..moveTo(offsets[0].dx, offsets[0].dy);
      for (var i = 0; i < offsets.length - 1; i++) {
        final p0 = offsets[i];
        final p1 = offsets[i + 1];
        final cx = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
      }

      // Gradient fill below the line
      final fillPath = Path.from(linePath)
        ..lineTo(offsets.last.dx, chartRect.bottom)
        ..lineTo(offsets.first.dx, chartRect.bottom)
        ..close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withAlpha(35), color.withAlpha(5)],
        ).createShader(chartRect);
      canvas.drawPath(fillPath, fillPaint);

      // Line stroke
      final linePaint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, linePaint);

      // Dots at each data point
      for (final pt in offsets) {
        // White background ring
        canvas.drawCircle(pt, 5.5, Paint()..color = Colors.white);
        // Colored border
        canvas.drawCircle(
          pt,
          5.5,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
        // Solid center dot
        canvas.drawCircle(pt, 2.5, Paint()..color = color);
      }
    }

    drawLine(incomePoints, incomeColor);
    drawLine(expensePoints, expenseColor);
  }

  /// Draw a dashed line between two points.
  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final length = math.sqrt(dx * dx + dy * dy);
    final steps = (length / (dashWidth + dashSpace)).ceil();
    final stepDx = dx / steps;
    final stepDy = dy / steps;
    for (var i = 0; i < steps; i++) {
      final x1 = start.dx + stepDx * i;
      final y1 = start.dy + stepDy * i;
      final x2 = start.dx + stepDx * (i + 0.5);
      final y2 = start.dy + stepDy * (i + 0.5);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
  }

  /// Compute a nice round max value for the Y-axis.
  double _niceMax(double max) {
    if (max <= 0) return 1;
    final exp = (math.log(max) / math.ln10).floor();
    final magnitude = math.pow(10, exp).toDouble();
    final residual = max / magnitude;
    if (residual <= 1.2) return magnitude * 1.5;
    if (residual <= 2) return magnitude * 2;
    if (residual <= 3) return magnitude * 3;
    if (residual <= 5) return magnitude * 5;
    if (residual <= 7.5) return magnitude * 7.5;
    return magnitude * 10;
  }

  /// Format large numbers compactly for Y-axis labels.
  String _formatYLabel(double value) {
    if (value >= 1e9) return '${(value / 1e9).toStringAsFixed(1)}M';
    if (value >= 1e6) return '${(value / 1e6).toStringAsFixed(0)}jt';
    if (value >= 1e3) return '${(value / 1e3).toStringAsFixed(0)}rb';
    return value.toInt().toString();
  }

  @override
  bool shouldRepaint(covariant LineChartPainter oldDelegate) {
    return oldDelegate.incomePoints != incomePoints ||
        oldDelegate.expensePoints != expensePoints ||
        oldDelegate.labels != labels;
  }
}
