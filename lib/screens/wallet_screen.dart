// lib/screens/wallet_screen.dart
// Wallet / Accounts screen — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/models/debt_loan_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/screens/add_edit_account_screen.dart';
import 'package:catat_uang/screens/debt_report_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {

  final _currencyFmt =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.background,
      body: CustomScrollView(
        slivers: [
          // ─── AppBar ───
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTokens.surface,
            shadowColor: const Color(0xFF000000).withAlpha(15),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppTokens.primary),
              onPressed: () {},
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
              IconButton(
                icon: const Icon(Icons.search_rounded, color: AppTokens.primary),
                onPressed: () {},
              ),
            ],
          ),

          // ─── Content ───
          SliverToBoxAdapter(
            child: ValueListenableBuilder<Box<Account>>(
              valueListenable: Hive.box<Account>('accounts').listenable(),
              builder: (context, accountsBox, _) {
                final accounts = accountsBox.values
                    .where((a) => a.isActive)
                    .toList()
                  ..sort((a, b) => a.namaAkun.compareTo(b.namaAkun));

                double totalAsset = 0;
                double totalDebt = 0;
                for (final a in accounts) {
                  if (a.isAsset) {
                    totalAsset += a.saldoSaatIni;
                  } else if (a.isDebt) {
                    totalDebt += a.saldoSaatIni;
                  }
                }
                final netWorth = totalAsset - totalDebt;

                return ValueListenableBuilder<Box<DebtLoan>>(
                  valueListenable: Hive.box<DebtLoan>('debt_loans').listenable(),
                  builder: (context, debtBox, __) {
                    final debtLoans = debtBox.values.toList();
                    final piutangList =
                        debtLoans.where((d) => d.tipe == 'piutang').toList();
                    final utangList =
                        debtLoans.where((d) => d.tipe == 'utang').toList();
                    final piutangTotal = piutangList.fold<double>(
                        0,
                        (sum, d) =>
                            sum + (d.jumlahPokok - d.jumlahTerbayar));
                    final utangTotal = utangList.fold<double>(
                        0,
                        (sum, d) =>
                            sum + (d.jumlahPokok - d.jumlahTerbayar));

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.containerMargin,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),

                          // ─── Net Worth Card ───
                          _buildNetWorthCard(
                              netWorth, totalAsset, totalDebt),
                          const SizedBox(height: AppTokens.sectionGap),

                          // ─── Donut Chart Komposisi Aset ───
                          _buildAssetCompositionChart(accounts),
                          const SizedBox(height: AppTokens.stackGap),

                          // ─── Trend Card ───
                          _buildNetWorthTrendCard(totalAsset, totalDebt),
                          const SizedBox(height: AppTokens.sectionGap),

                          // ─── Daftar Akun ───
                          Text(
                            'Daftar Akun',
                            style: TextStyle(fontFamily: 'Sora',
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppTokens.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppTokens.stackGap),

                          if (accounts.isEmpty)
                            _buildEmptyState()
                          else
                            ...accounts.map(_buildAccountItem),

                          const SizedBox(height: AppTokens.stackGap),

                          // ─── Tambah Akun Baru ───
                          _buildAddAccountButton(),
                          const SizedBox(height: AppTokens.sectionGap),

                          // ─── Piutang / Utang Bento ───
                          _buildDebtBento(
                            piutangTotal,
                            piutangList.length,
                            utangTotal,
                            utangList.length,
                            debtLoans,
                          ),

                          const SizedBox(height: 100),
                        ],
                      ),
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

  // ─── Net Worth Card ───

  Widget _buildNetWorthCard(
      double netWorth, double totalAsset, double totalDebt) {
    return Container(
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
          // Label + info icon
          Row(
            children: [
              Text(
                'Total Kekayaan Bersih',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppTokens.outline,
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Large amount
          Text(
            _currencyFmt.format(netWorth),
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          // Divider
          Container(height: 1, color: AppTokens.surfaceVariant),
          const SizedBox(height: 16),

          // Aset | Utang grid
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL ASET',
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
                          child: const Icon(Icons.arrow_upward_rounded,
                              size: 14, color: AppTokens.statusSafe),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _currencyFmt.format(totalAsset),
                            style: TextStyle(fontFamily: 'Sora',
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppTokens.statusSafe,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppTokens.surfaceVariant,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL UTANG',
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
                            child: const Icon(Icons.arrow_downward_rounded,
                                size: 14, color: AppTokens.statusCritical),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _currencyFmt.format(totalDebt),
                              style: TextStyle(fontFamily: 'Sora',
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppTokens.statusCritical,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Account Items ───

  static const List<Color> _iconBgColors = [
    AppTokens.primaryContainer,
    AppTokens.secondaryContainer,
    AppTokens.tertiaryContainer,
  ];

  Widget _buildAccountItem(Account account) {
    final isNegative = account.saldoSaatIni < 0;
    final colorIdx = account.id.hashCode.abs() % _iconBgColors.length;
    final iconBg = isNegative ? AppTokens.errorContainer : _iconBgColors[colorIdx];
    final iconPath = _getAccountIconPath(account.accountType);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEditAccountScreen(account: account),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTokens.surfaceWhite,
            borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
            boxShadow: AppTokens.cardShadow,
            border: isNegative
                ? const Border(
                    left: BorderSide(
                      color: AppTokens.statusCritical,
                      width: 4,
                    ),
                  )
                : null,
          ),
          child: Row(
            children: [
              // Colored circle icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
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

              // Account name + type label
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.namaAkun,
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTokens.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      account.tipeAkun.toUpperCase(),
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
                _currencyFmt.format(account.saldoSaatIni),
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isNegative
                      ? AppTokens.statusCritical
                      : AppTokens.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Image.asset(
            'assets/coffee/grafik/empty-state.png',
            width: 120,
            height: 120,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada akun',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 16,
              color: AppTokens.outline,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tekan "Tambah Akun Baru" di bawah untuk mulai.',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 14,
              color: AppTokens.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Tambah Akun Baru (dashed border) ───

  Widget _buildAddAccountButton() {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push<Account>(
          context,
          MaterialPageRoute(builder: (_) => const AddEditAccountScreen()),
        );
        if (result != null && mounted) {
          final box = Hive.box<Account>('accounts');
          await box.put(result.id, result);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          border: Border.all(
            color: AppTokens.outlineVariant,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_rounded,
                size: 22, color: AppTokens.primary),
            const SizedBox(width: 8),
            Text(
              'Tambah Akun Baru',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTokens.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Donut Chart Komposisi Aset ───

  Widget _buildAssetCompositionChart(List<Account> accounts) {
    // Group by account type
    final Map<String, double> byType = {};
    for (final a in accounts) {
      if (a.saldoSaatIni > 0) {
        final type = _normalizeAccountType(a.tipeAkun);
        byType[type] = (byType[type] ?? 0) + a.saldoSaatIni;
      }
    }

    if (byType.isEmpty) return const SizedBox.shrink();

    final total = byType.values.fold(0.0, (s, v) => s + v);
    final colors = [
      AppTokens.primary,
      AppTokens.secondary,
      AppTokens.tertiary,
      AppTokens.statusCaution,
      AppTokens.primaryContainer,
    ];
    final entries = byType.entries.toList();

    return Container(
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
            'Komposisi Aset',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Donut chart (custom painted)
              SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(
                  painter: _DonutChartPainter(
                    values: entries.map((e) => e.value).toList(),
                    colors: List.generate(entries.length, (i) => colors[i % colors.length]),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${entries.length}',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.onSurface,
                          ),
                        ),
                        Text(
                          'Tipe',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 10,
                            color: AppTokens.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Legend
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(entries.length, (i) {
                    final e = entries[i];
                    final pct = total > 0 ? (e.value / total * 100).round() : 0;
                    final color = colors[i % colors.length];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              e.key,
                              style: TextStyle(
                                fontFamily: 'Hanken Grotesk',
                                fontSize: 14,
                                color: AppTokens.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            '$pct%',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _normalizeAccountType(String tipe) {
    final t = tipe.toLowerCase();
    if (t.contains('cash') || t.contains('kas') || t.contains('tunai')) return 'Cash';
    if (t.contains('bank') || t.contains('deposit') || t.contains('tabungan')) return 'Bank';
    if (t.contains('e-wallet') || t.contains('ewallet') || t.contains('virtual') || t.contains('gopay') || t.contains('ovo') || t.contains('dana')) return 'E-Wallet';
    if (t.contains('credit') || t.contains('kartu')) return 'Kartu Kredit';
    if (t.contains('invest')) return 'Investasi';
    return tipe.isNotEmpty ? tipe[0].toUpperCase() + tipe.substring(1) : 'Lainnya';
  }

  // ─── Net Worth Trend Card ───

  Widget _buildNetWorthTrendCard(double totalAsset, double totalDebt) {
    // Calculate this month vs last month spending
    final now = DateTime.now();
    final txBox = Hive.box<Transaction>('transactions');

    final thisMonthStart = DateTime(now.year, now.month, 1);
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime(now.year, now.month, 0, 23, 59, 59);

    double thisMonthExpense = 0;
    double lastMonthExpense = 0;
    for (final t in txBox.values) {
      if (t.type == 'pengeluaran') {
        if (!t.timestamp.isBefore(thisMonthStart)) {
          thisMonthExpense += t.nominal;
        } else if (!t.timestamp.isBefore(lastMonthStart) && !t.timestamp.isAfter(lastMonthEnd)) {
          lastMonthExpense += t.nominal;
        }
      }
    }

    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = now.day;
    final projectedThisMonth = daysPassed > 0 ? thisMonthExpense / daysPassed * daysInMonth : thisMonthExpense;

    double trendPct = 0;
    if (lastMonthExpense > 0) {
      trendPct = ((lastMonthExpense - projectedThisMonth) / lastMonthExpense * 100);
    }
    final isPositive = trendPct >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (isPositive ? AppTokens.statusSafe : AppTokens.statusCritical).withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: isPositive ? AppTokens.statusSafe : AppTokens.statusCritical,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trend Pengeluaran',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.outline,
                    letterSpacing: 0.05,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lastMonthExpense > 0
                      ? '${isPositive ? 'Pengeluaran turun' : 'Pengeluaran naik'} ${trendPct.abs().toStringAsFixed(0)}% dari bulan lalu'
                      : 'Belum ada data bulan lalu',
                  style: TextStyle(
                    fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isPositive ? AppTokens.statusSafe : AppTokens.statusCritical,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Proyeksi: ${_currencyFmt.format(projectedThisMonth)}',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    color: AppTokens.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Piutang / Utang Bento ───

  Widget _buildDebtBento(
    double piutangTotal,
    int piutangCount,
    double utangTotal,
    int utangCount,
    List<DebtLoan> allDebtLoans,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Piutang
        Expanded(
          child: GestureDetector(
            onTap: () => _navigateToDebtReport(allDebtLoans),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTokens.primaryContainer,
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
                  Text(
                    'PIUTANG',
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTokens.onPrimaryContainer.withAlpha(200),
                      letterSpacing: 0.05,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _currencyFmt.format(piutangTotal),
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$piutangCount Orang',
                    style: TextStyle(fontFamily: 'Hanken Grotesk',
                      fontSize: 14,
                      color: AppTokens.onPrimaryContainer.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),

        // Utang
        Expanded(
          child: GestureDetector(
            onTap: () => _navigateToDebtReport(allDebtLoans),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTokens.errorContainer,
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
                  Text(
                    'UTANG',
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTokens.onErrorContainer.withAlpha(200),
                      letterSpacing: 0.05,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _currencyFmt.format(utangTotal),
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$utangCount Tagihan',
                    style: TextStyle(fontFamily: 'Hanken Grotesk',
                      fontSize: 14,
                      color: AppTokens.onErrorContainer.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Helpers ───

  void _navigateToDebtReport(List<DebtLoan> debtLoans) {
    final transactions =
        Hive.box<Transaction>('transactions').values.toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DebtReportScreen(
          transaksi: transactions,
          debtLoans: debtLoans,
          onUpdate: (_, __) {},
        ),
      ),
    );
  }

  String _getAccountIconPath(String accountType) {
    switch (accountType) {
      case 'cash':
      case 'Cash':
      case 'kas':
      case 'tunai':
        return 'assets/coffee/icons/akun/kas-tunai.png';
      case 'Bank':
      case 'bank':
      case 'deposit':
        return 'assets/coffee/icons/akun/bank.png';
      case 'E-Wallet':
      case 'e-wallet':
      case 'virtual':
        return 'assets/coffee/icons/akun/e-wallet.png';
      case 'Credit Card':
      case 'credit_card':
        return 'assets/coffee/icons/akun/kartu-kredit.png';
      case 'investment':
      case 'investasi':
        return 'assets/coffee/icons/akun/investasi.png';
      case 'savings':
      case 'tabungan':
        return 'assets/coffee/icons/akun/tabungan.png';
      case 'loan':
      case 'pinjaman':
        return 'assets/coffee/icons/akun/pinjaman.png';
      default:
        return 'assets/coffee/icons/akun/kas-tunai.png';
    }
  }
}

/// Custom painter for donut chart.
class _DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 20.0;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final total = values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
