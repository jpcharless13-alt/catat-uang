// lib/screens/dashboard_screen.dart
// Home Dashboard — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/models/debt_loan_model.dart';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/screens/transaction_screen.dart';
import 'package:catat_uang/screens/calendar_screen.dart';
import 'package:catat_uang/screens/saldo_aman_screen.dart';
import 'package:catat_uang/screens/export_screen.dart';
import 'package:catat_uang/screens/transaction_list_screen.dart';
import 'package:catat_uang/screens/budget_screen.dart';
import 'package:catat_uang/screens/financial_goals_screen.dart';
import 'package:catat_uang/screens/account_list_screen.dart';
import 'package:catat_uang/screens/book_list_screen.dart';
import 'package:catat_uang/screens/category_list_screen.dart';
import 'package:catat_uang/screens/backup_screen.dart';
import 'package:catat_uang/screens/persona_selector_screen.dart';
import 'package:catat_uang/screens/catat_screen.dart';
import 'package:catat_uang/widgets/month_selector.dart';
import 'package:catat_uang/widgets/insight_card.dart';
import 'package:catat_uang/widgets/level_badge.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const DashboardScreen({super.key, this.onNavigateToTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTokens.backgroundFaint,
      drawer: _buildDrawer(context),
      body: CustomScrollView(
        slivers: [
          // ─── Top App Bar ───
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTokens.surface,
            shadowColor: const Color(0xFF000000).withAlpha(15),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppTokens.primary),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            title: Text(
              'Catat Uang',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTokens.primary,
              ),
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: AppTokens.primary),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Notifikasi akan segera hadir!',
                            style: TextStyle(fontFamily: 'Hanken Grotesk'),
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTokens.statusCritical,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.search_rounded, color: AppTokens.primary),
                onPressed: () => _showSearchDialog(),
              ),
            ],
          ),
          // ─── Main Content ───
          SliverToBoxAdapter(
            child: ValueListenableBuilder<Box>(
              valueListenable: Hive.box('settings').listenable(),
              builder: (context, settingsBox, _) {
                return ValueListenableBuilder<Box<Transaction>>(
                  valueListenable: Hive.box<Transaction>('transactions').listenable(),
                  builder: (context, transactionBox, _) {
                    final transactions = transactionBox.values.toList();
                    transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));

                    return ValueListenableBuilder<Box<Account>>(
                      valueListenable: Hive.box<Account>('accounts').listenable(),
                      builder: (context, accountsBox, __) {
                        final accounts = accountsBox.values.toList();

                        return ValueListenableBuilder<Box<DebtLoan>>(
                          valueListenable: Hive.box<DebtLoan>('debt_loans').listenable(),
                          builder: (context, debtLoansBox, ___) {
                            return ValueListenableBuilder<Box<FinancialGoal>>(
                              valueListenable: Hive.box<FinancialGoal>('goals').listenable(),
                              builder: (context, goalsBox, ____) {
                                final goals = goalsBox.values.toList();

                                return ValueListenableBuilder<Box<Budget>>(
                                  valueListenable: Hive.box<Budget>('budgets').listenable(),
                                  builder: (context, budgetsBox, _____) {
                                    final budgets = budgetsBox.values.toList();

                                    // Calculate data
                                    final startOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
                                    final endOfMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0, 23, 59, 59);

                                    final monthTransactions = transactions.where((t) =>
                                        !t.timestamp.isBefore(startOfMonth) &&
                                        !t.timestamp.isAfter(endOfMonth)).toList();

                                    final income = monthTransactions
                                        .where((t) => t.type == 'pemasukan')
                                        .fold(0.0, (sum, t) => sum + t.nominal);
                                    final expense = monthTransactions
                                        .where((t) => t.type == 'pengeluaran')
                                        .fold(0.0, (sum, t) => sum + t.nominal);
                                    final totalSaldo = accounts.fold(0.0, (sum, a) => sum + a.saldoSaatIni);
                                    final recentTransactions = transactions.take(5).toList();

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppTokens.containerMargin,
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 16),
                                          // ─── Month Selector ───
                                          _buildMonthSelector(),
                                          const SizedBox(height: AppTokens.sectionGap),

                                          // ─── Summary Card ───
                                          _buildSummaryCard(totalSaldo, income, expense),
                                          const SizedBox(height: AppTokens.sectionGap),

                                          // ─── Quick Actions ───
                                          _buildQuickActions(),
                                          const SizedBox(height: AppTokens.sectionGap),

                                          // ─── Saldo Aman Card ───
                                          _buildSaldoAmanCard(totalSaldo),
                                          const SizedBox(height: AppTokens.stackGap),

                                          // ─── Level Badge ───
                                          const LevelBadge(),
                                          const SizedBox(height: AppTokens.stackGap),

                                          // ─── Coaching Message ───
                                          _buildCoachingMessage(),
                                          const SizedBox(height: AppTokens.stackGap),

                                          // ─── Insight Card ───
                                          const InsightCard(),
                                          const SizedBox(height: AppTokens.sectionGap),

                                          // ─── Budget & Goals Bento ───
                                          _buildBudgetGoalsBento(budgets, goals, expense, transactions),
                                          const SizedBox(height: AppTokens.sectionGap),

                                          // ─── Recent Transactions ───
                                          _buildRecentTransactions(recentTransactions),
                                          const SizedBox(height: 100), // Bottom nav padding
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        );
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

  // ─── Search Dialog ───
  void _showSearchDialog() {
    final searchController = TextEditingController();
    final transactionBox = Hive.box<Transaction>('transactions');
    List<Transaction> results = [];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          title: Text(
            'Cari Transaksi',
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Cari deskripsi, kategori, atau tag...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (query) {
                    if (query.isEmpty) {
                      setDialogState(() => results = []);
                      return;
                    }
                    final q = query.toLowerCase();
                    setDialogState(() {
                      results = transactionBox.values.where((t) {
                        return t.deskripsi.toLowerCase().contains(q) ||
                            t.kategori.toLowerCase().contains(q) ||
                            (t.tags?.any((tag) => tag.toLowerCase().contains(q)) ?? false);
                      }).toList();
                    });
                  },
                ),
                const SizedBox(height: 12),
                if (results.isNotEmpty)
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final t = results[index];
                        final isIncome = t.type == 'pemasukan';
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isIncome
                                ? AppTokens.statusSafe.withAlpha(25)
                                : AppTokens.statusCritical.withAlpha(25),
                            child: Icon(
                              isIncome ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                              color: isIncome ? AppTokens.statusSafe : AppTokens.statusCritical,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            t.deskripsi.isNotEmpty ? t.deskripsi : t.kategori,
                            style: TextStyle(fontFamily: 'Hanken Grotesk',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${t.kategori} • ${DateFormat('dd MMM yyyy').format(t.timestamp)}',
                            style: TextStyle(fontFamily: 'JetBrains Mono',
                              fontSize: 11,
                              color: AppTokens.outline,
                            ),
                          ),
                          trailing: Text(
                            '${isIncome ? '+' : '-'}${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(t.nominal)}',
                            style: TextStyle(fontFamily: 'Hanken Grotesk',
                              fontWeight: FontWeight.w700,
                              color: isIncome ? AppTokens.statusSafe : AppTokens.onSurface,
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else if (searchController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Tidak ditemukan',
                      style: TextStyle(fontFamily: 'Hanken Grotesk',
                        color: AppTokens.outline,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Ketik untuk mencari transaksi',
                      style: TextStyle(fontFamily: 'Hanken Grotesk',
                        color: AppTokens.outline,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Tutup',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  color: AppTokens.outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Month Selector ───
  Widget _buildMonthSelector() {
    final monthName = DateFormat('MMMM yyyy', 'id_ID').format(_currentMonth);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () {
            setState(() {
              _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
            });
          },
          icon: const Icon(Icons.chevron_left_rounded, color: AppTokens.outline),
        ),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _currentMonth,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) {
              setState(() {
                _currentMonth = DateTime(picked.year, picked.month, 1);
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: AppTokens.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF000000).withAlpha(10),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              monthName[0].toUpperCase() + monthName.substring(1),
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTokens.onSurface,
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            setState(() {
              _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
            });
          },
          icon: const Icon(Icons.chevron_right_rounded, color: AppTokens.outline),
        ),
      ],
    );
  }

  // ─── Summary Card ───
  Widget _buildSummaryCard(double totalSaldo, double income, double expense) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Stack(
        children: [
          // Decorative blob
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: AppTokens.primaryFixed.withAlpha(100),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Saldo',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  color: AppTokens.outline,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(totalSaldo),
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              // Divider
              Container(
                height: 1,
                color: AppTokens.surfaceVariant,
              ),
              const SizedBox(height: 16),
              // Income & Expense row
              Row(
                children: [
                  // Income
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Income',
                          style: TextStyle(fontFamily: 'JetBrains Mono',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTokens.outline,
                            letterSpacing: 0.05,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppTokens.statusSafe.withAlpha(25),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.arrow_upward_rounded, size: 14, color: AppTokens.statusSafe),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatShortCurrency(income),
                              style: TextStyle(fontFamily: 'Hanken Grotesk',
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppTokens.statusSafe,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Expense
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Expense',
                        style: TextStyle(fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTokens.outline,
                          letterSpacing: 0.05,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: AppTokens.statusCritical.withAlpha(25),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_downward_rounded, size: 14, color: AppTokens.statusCritical),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatShortCurrency(expense),
                            style: TextStyle(fontFamily: 'Hanken Grotesk',
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTokens.statusCritical,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Quick Actions ───
  Widget _buildQuickActions() {
    return Row(
      children: [
        _quickAction(
          iconPath: 'assets/coffee/icons/fitur/fitur-tag.png',
          label: 'Catat',
          bgColor: AppTokens.primaryContainer,
          fgColor: AppTokens.onPrimaryContainer,
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const TransactionScreen(initialType: 'pengeluaran'),
          )),
        ),
        const SizedBox(width: 16),
        _quickAction(
          iconPath: 'assets/coffee/icons/fitur/fitur-saldo-aman.png',
          label: 'Cek Saldo',
          bgColor: AppTokens.secondaryContainer,
          fgColor: AppTokens.onSecondaryContainer,
          onTap: () => Navigator.pushNamed(context, '/saldo-aman'),
        ),
        const SizedBox(width: 16),
        _quickAction(
          iconPath: 'assets/coffee/icons/fitur/fitur-kalender.png',
          label: 'Kalender',
          bgColor: AppTokens.tertiaryContainer,
          fgColor: AppTokens.onTertiaryContainer,
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const CalendarScreen(),
          )),
        ),
        const SizedBox(width: 16),
        _quickAction(
          iconPath: 'assets/coffee/icons/fitur/fitur-export.png',
          label: 'Export',
          bgColor: AppTokens.surfaceContainerHigh,
          fgColor: AppTokens.onSurface,
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const ExportScreen(),
          )),
        ),
      ],
    );
  }

  Widget _quickAction({
    required String iconPath,
    required String label,
    required Color bgColor,
    required Color fgColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF000000).withAlpha(10),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Image.asset(iconPath, width: 28, height: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.onSurfaceVariant,
                letterSpacing: 0.05,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─── Saldo Aman Card ───
  Widget _buildSaldoAmanCard(double totalSaldo) {
    final jatahHarian = totalSaldo / 30;
    final statusColor = jatahHarian > 20000
        ? AppTokens.statusSafe
        : jatahHarian > 10000
            ? AppTokens.statusCaution
            : AppTokens.statusCritical;
    final statusText = jatahHarian > 20000
        ? 'AMAN'
        : jatahHarian > 10000
            ? 'HATI-HATI'
            : 'KRITIS';
    final progress = (jatahHarian / 50000).clamp(0.0, 1.0);

    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => const SaldoAmanScreen(),
      )),
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      child: Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
        border: Border(
          left: BorderSide(color: statusColor, width: 6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.shield_rounded, color: statusColor, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Jatah Harian',
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(38),
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                    letterSpacing: 0.05,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(jatahHarian),
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/hari',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 16,
                    color: AppTokens.outline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              Text(
                'Sisa 14 hari',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppTokens.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(statusColor),
            ),
          ),
        ],
      ),
      ),
    );
  }

  // ─── Coaching Message ───
  Widget _buildCoachingMessage() {
    // Generate dynamic coaching message from transaction data
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final transactionBox = Hive.box<Transaction>('transactions');
    final weekTxns = transactionBox.values.where((t) =>
        t.type == 'pengeluaran' &&
        t.timestamp.isAfter(weekStart)).toList();
    final totalWeek = weekTxns.fold(0.0, (sum, t) => sum + t.nominal);

    // Group by kategori
    final Map<String, double> byCategory = {};
    for (final t in weekTxns) {
      byCategory[t.kategori] = (byCategory[t.kategori] ?? 0) + t.nominal;
    }
    final sorted = byCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    String message;
    if (sorted.isNotEmpty && totalWeek > 0) {
      final topCat = sorted.first;
      final pct = (topCat.value / totalWeek * 100).round();
      message = 'Minggu ini $pct% uangmu habis untuk ${topCat.key}. Yuk pantau terus agar keuangan tetap sehat!';
    } else {
      message = 'Yuk mulai catat transaksimu hari ini! Dengan mencatat, kamu bisa lebih bijak mengelola uang.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        border: Border.all(color: AppTokens.surfaceContainerHighest),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('😊', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 16,
                color: AppTokens.onSurfaceVariant,
                height: 24 / 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Budget & Saving Goals Bento Grid ───
  Widget _buildBudgetGoalsBento(List<Budget> budgets, List<FinancialGoal> goals, double totalExpense, List<Transaction> transactions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Budget card ───
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => BudgetScreen(budgets: budgets),
          )),
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTokens.surfaceWhite,
              borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF000000).withAlpha(10),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Budget',
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTokens.onSurface,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppTokens.outline, size: 20),
                  ],
                ),
                const SizedBox(height: 16),
                if (budgets.isNotEmpty)
                  ...budgets.take(2).map((b) => _buildBudgetItem(b, transactions))
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.account_balance_wallet_outlined, size: 32, color: AppTokens.outline),
                          const SizedBox(height: 8),
                          Text(
                            'Belum ada budget',
                            style: TextStyle(fontFamily: 'Hanken Grotesk',
                              fontSize: 14,
                              color: AppTokens.outline,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ketuk untuk membuat budget pertama',
                            style: TextStyle(fontFamily: 'JetBrains Mono',
                              fontSize: 11,
                              color: AppTokens.outlineVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // ─── Saving Goals section (horizontal scroll) ───
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const FinancialGoalsScreen(),
          )),
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTokens.surfaceWhite,
              borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF000000).withAlpha(10),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Saving Goals',
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTokens.onSurface,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppTokens.outline, size: 20),
                  ],
                ),
                const SizedBox(height: 16),
                if (goals.isNotEmpty)
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        final pct = goal.targetNominal > 0
                            ? ((goal.danaTerkumpul / goal.targetNominal) * 100).toInt()
                            : 0;
                        return Padding(
                          padding: EdgeInsets.only(
                            right: index < goals.length - 1 ? 12 : 0,
                          ),
                          child: _buildGoalSlideCard(goal, pct),
                        );
                      },
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.savings_outlined, size: 32, color: AppTokens.outline),
                          const SizedBox(height: 8),
                          Text(
                            'Belum ada saving goal',
                            style: TextStyle(fontFamily: 'Hanken Grotesk',
                              fontSize: 14,
                              color: AppTokens.outline,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ketuk untuk membuat goal pertama',
                            style: TextStyle(fontFamily: 'JetBrains Mono',
                              fontSize: 11,
                              color: AppTokens.outlineVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (goals.length > 1) ...[
                  const SizedBox(height: 12),
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(goals.length, (i) {
                      return Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == 0 ? AppTokens.primary : AppTokens.surfaceVariant,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── Single Goal Slide Card (for horizontal scroll) ───
  Widget _buildGoalSlideCard(FinancialGoal? goal, int pct) {
    final name = goal?.namaTujuan ?? 'Motor Baru';
    final Widget icon;
    final n = name.toLowerCase();
    if (n.contains('motor') || n.contains('mobil') || n.contains('kendaraan')) {
      icon = Icon(Icons.two_wheeler_rounded, color: AppTokens.primary, size: 20);
    } else if (n.contains('rumah') || n.contains('home')) {
      icon = Icon(Icons.home_rounded, color: AppTokens.primary, size: 20);
    } else if (n.contains('liburan') || n.contains('travel')) {
      icon = Icon(Icons.flight_rounded, color: AppTokens.primary, size: 20);
    } else if (n.contains('darurat') || n.contains('emergency')) {
      icon = Icon(Icons.shield_rounded, color: AppTokens.primary, size: 20);
    } else if (n.contains('gadget') || n.contains('laptop') || n.contains('hp')) {
      icon = Icon(Icons.devices_rounded, color: AppTokens.primary, size: 20);
    } else {
      icon = Image.asset('assets/coffee/icons/akun/tabungan.png', width: 20, height: 20);
    }

    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTokens.primaryFixed.withAlpha(60),
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        border: Border.all(color: AppTokens.primary.withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              icon,
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$pct%',
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.primary,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                child: LinearProgressIndicator(
                  value: pct / 100,
                  minHeight: 6,
                  backgroundColor: AppTokens.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation(AppTokens.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetItem(Budget budget, List<Transaction> allTransactions) {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    final monthTxns = allTransactions.where((t) =>
        t.type == 'pengeluaran' &&
        t.kategori == budget.kategori &&
        !t.timestamp.isBefore(startOfMonth) &&
        !t.timestamp.isAfter(endOfMonth)).toList();
    final spent = monthTxns.fold(0.0, (sum, t) => sum + t.nominal);
    final progress = budget.totalAnggaran > 0
        ? (spent / budget.totalAnggaran).clamp(0.0, 1.0)
        : 0.0;
    final color = progress > 0.9
        ? AppTokens.statusCritical
        : progress > 0.7
            ? AppTokens.statusCaution
            : AppTokens.statusSafe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                budget.kategori,
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTokens.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetItemSample(String name, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.restaurant_rounded, size: 18, color: AppTokens.tertiary),
                const SizedBox(width: 8),
                Text(
                  name,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 16,
                    color: AppTokens.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppTokens.surfaceVariant,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Hati-hati, hampir limit!',
          style: TextStyle(fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTokens.outline,
          ),
        ),
      ],
    );
  }

  // ─── Recent Transactions ───
  Widget _buildRecentTransactions(List<Transaction> transactions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transaksi Terakhir',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTokens.onSurface,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => const TransactionListScreen(),
              )),
              child: Text(
                'Lihat Semua',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const TransactionListScreen(),
          )),
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTokens.surfaceWhite,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF000000).withAlpha(10),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: transactions.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/coffee/grafik/empty-state.png',
                          width: 100,
                          height: 100,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada transaksi',
                          style: TextStyle(fontFamily: 'Hanken Grotesk',
                            color: AppTokens.outline,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: transactions.asMap().entries.map((entry) {
                    final t = entry.value;
                    final isLast = entry.key == transactions.length - 1;
                    return Column(
                      children: [_buildTransactionItem(t), if (!isLast) const Divider()],
                    );
                  }).toList(),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(Transaction t) {
    final isIncome = t.type == 'pemasukan';
    final color = isIncome ? AppTokens.statusSafe : AppTokens.onSurface;
    final bgColor = isIncome
        ? AppTokens.statusSafe.withAlpha(50)
        : AppTokens.tertiaryContainer.withAlpha(75);
    final iconPath = _getCategoryIconPath(t.kategori);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Category icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                iconPath,
                width: 24,
                height: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Name & account
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.deskripsi.isNotEmpty ? t.deskripsi : t.kategori,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${t.fromAccountId ?? "Cash"} • ${DateFormat('HH:mm').format(t.timestamp)}',
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.outline,
                    letterSpacing: 0.05,
                  ),
                ),
              ],
            ),
          ),
          // Amount
          Text(
            '${isIncome ? '+' : '-'}${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(t.nominal)}',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryIconPath(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
      case 'makan':
        return 'assets/coffee/icons/kategori/makanan.png';
      case 'minuman':
      case 'kopi':
      case 'cafe':
        return 'assets/coffee/icons/kategori/kopi-minuman.png';
      case 'bahan_baku':
      case 'bahanbaku':
        return 'assets/coffee/icons/kategori/bahan-baku.png';
      case 'transportasi':
      case 'transport':
        return 'assets/coffee/icons/kategori/transportasi.png';
      case 'nongkrong':
      case 'hangout':
        return 'assets/coffee/icons/kategori/nongkrong.png';
      case 'belanja':
      case 'belanja_online':
        return 'assets/coffee/icons/kategori/belanja-online.png';
      case 'tagihan':
        return 'assets/coffee/icons/kategori/tagihan.png';
      case 'hiburan':
        return 'assets/coffee/icons/kategori/hiburan.png';
      case 'kesehatan':
        return 'assets/coffee/icons/kategori/kesehatan.png';
      case 'gaji':
      case 'pemasukan':
      case 'omzet':
        return 'assets/coffee/icons/kategori/omzet.png';
      default:
        return 'assets/coffee/icons/kategori/kopi-minuman.png';
    }
  }

  String _formatShortCurrency(double amount) {
    if (amount >= 1000000) {
      return 'Rp${(amount / 1000000).toStringAsFixed(0)}jt';
    } else if (amount >= 1000) {
      return 'Rp${(amount / 1000).toStringAsFixed(0)}rb';
    }
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  // ─── Drawer Menu ───
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppTokens.surface,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTokens.primaryFixed,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded, color: AppTokens.primary, size: 28),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Catat Uang',
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kelola keuanganmu',
                    style: TextStyle(fontFamily: 'Hanken Grotesk',
                      fontSize: 14,
                      color: AppTokens.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _drawerItem(
                    leadingWidget: Image.asset('assets/coffee/icons/akun/tabungan.png', width: 22, height: 22),
                    label: 'Saving Goals',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const FinancialGoalsScreen(),
                      ));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Wallet & Akun',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const AccountListScreen(),
                      ));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.pie_chart_rounded,
                    label: 'Budget',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const BudgetScreen(),
                      ));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Laporan',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const TransactionListScreen(),
                      ));
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16, height: 16),
                  _drawerItem(
                    icon: Icons.book_rounded,
                    label: 'Buku',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const BookListScreen(),
                      ));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.category_rounded,
                    label: 'Kategori',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const CategoryListScreen(),
                      ));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.import_export_rounded,
                    label: 'Export',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const ExportScreen(),
                      ));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.backup_rounded,
                    label: 'Backup',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const BackupScreen(),
                      ));
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16, height: 16),
                  _drawerItem(
                    icon: Icons.person_outline_rounded,
                    label: 'Persona',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const PersonaSelectorScreen(),
                      ));
                    },
                  ),
                  _drawerItem(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () {
                      Navigator.pop(context);
                      // Switch to Settings tab (index 4) via parent callback
                      if (widget.onNavigateToTab != null) {
                        widget.onNavigateToTab!(4);
                      }
                    },
                  ),
                ],
              ),
            ),
            // Version
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'v1.0.0',
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  color: AppTokens.outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    IconData? icon,
    Widget? leadingWidget,
    required String label,
    required VoidCallback onTap,
  }) {
    assert(icon != null || leadingWidget != null, 'Provide icon or leadingWidget');
    return ListTile(
      leading: leadingWidget ?? Icon(icon!, color: AppTokens.onSurfaceVariant, size: 22),
      title: Text(
        label,
        style: TextStyle(fontFamily: 'Hanken Grotesk',
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppTokens.onSurface,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
