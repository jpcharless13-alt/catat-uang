// lib/screens/calendar_screen.dart
// Calendar Screen — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/widgets/bottom_nav_with_fab.dart';
import 'package:catat_uang/screens/transaction_screen.dart';

/// Layar kalender bulanan dengan grid hari, ringkasan, dan daftar transaksi.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime? _selectedDate;
  int _toggleTab = 0; // 0 = Pengeluaran, 1 = Pemasukan, 2 = Total

  // ─── Helpers ───

  static const _dayHeaders = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  static const _toggleLabels = ['Pengeluaran', 'Pemasukan', 'Total'];

  String _monthLabel(DateTime m) {
    final raw = DateFormat('MMMM yyyy', 'id_ID').format(m);
    return raw[0].toUpperCase() + raw.substring(1);
  }

  String _currency(double v) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(v);

  String _shortCurrency(double v) {
    if (v >= 1000000) return 'Rp${(v / 1000000).toStringAsFixed(0)}jt';
    if (v >= 1000) return 'Rp${(v / 1000).toStringAsFixed(0)}rb';
    return _currency(v);
  }

  /// Returns first day offset (0=Mon based for Indonesian week starting Monday).
  /// Calendar grid shows Min(0)..Sab(6) so we need Sunday-first offset.
  int _firstDayOffset(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1).weekday; // Mon=1..Sun=7
    return firstDay % 7; // Convert to Sun=0, Mon=1, ... Sat=6
  }

  int _daysInMonth(DateTime month) =>
      DateTime(month.year, month.month + 1, 0).day;

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isSelected(DateTime date) {
    final s = _selectedDate;
    return s != null && date.year == s.year && date.month == s.month && date.day == s.day;
  }

  // ─── Build ───

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.backgroundFaint,
      appBar: AppBar(
        backgroundColor: AppTokens.surface,
        shadowColor: const Color(0xFF000000).withAlpha(15),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Catat Uang',
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTokens.primary,
          ),
        ),
      ),
      body: ValueListenableBuilder<Box<Transaction>>(
        valueListenable: Hive.box<Transaction>('transactions').listenable(),
        builder: (context, transactionBox, _) {
          final allTransactions = transactionBox.values.toList();

          // Filter to current month
          final startOfMonth = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
          final endOfMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0, 23, 59, 59);
          final monthTx = allTransactions.where((t) =>
              !t.timestamp.isBefore(startOfMonth) &&
              !t.timestamp.isAfter(endOfMonth)).toList();

          // Aggregate per-day amounts
          final dayIncome = <int, double>{};
          final dayExpense = <int, double>{};
          for (final t in monthTx) {
            final day = t.timestamp.day;
            if (t.type == 'pemasukan') {
              dayIncome[day] = (dayIncome[day] ?? 0) + t.nominal;
            } else if (t.type == 'pengeluaran') {
              dayExpense[day] = (dayExpense[day] ?? 0) + t.nominal;
            }
          }

          // Monthly totals
          final totalIncome = dayIncome.values.fold(0.0, (a, b) => a + b);
          final totalExpense = dayExpense.values.fold(0.0, (a, b) => a + b);
          final saldo = totalIncome - totalExpense;

          // Selected date transactions
          final selectedDayTx = _selectedDate != null
              ? monthTx.where((t) =>
                  t.timestamp.year == _selectedDate!.year &&
                  t.timestamp.month == _selectedDate!.month &&
                  t.timestamp.day == _selectedDate!.day).toList()
              : <Transaction>[];
          selectedDayTx.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.containerMargin,
                    vertical: AppTokens.stackGap,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── Month Selector ───
                      _buildMonthSelector(),
                      const SizedBox(height: AppTokens.stackGap),

                      // ─── View Toggle ───
                      _buildToggle(),
                      const SizedBox(height: AppTokens.stackGap),

                      // ─── Calendar Grid ───
                      _buildCalendarGrid(dayIncome, dayExpense),
                      const SizedBox(height: AppTokens.stackGap),

                      // ─── Monthly Summary Card ───
                      _buildMonthlySummary(totalIncome, totalExpense, saldo),
                      const SizedBox(height: AppTokens.stackGap),

                      // ─── Selected Date Transactions ───
                      if (_selectedDate != null) ...[
                        _buildSelectedDateHeader(),
                        const SizedBox(height: 12),
                        if (selectedDayTx.isEmpty)
                          _buildEmptyDateCard()
                        else
                          ...selectedDayTx.map((t) => _buildTransactionTile(t)),
                      ],

                      const SizedBox(height: 100), // BottomNav padding
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavWithFab(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pop();
          }
        },
        onFabTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TransactionScreen(initialType: 'pengeluaran'),
            ),
          );
        },
      ),
    );
  }

  // ─── Month Selector ───

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () {
            setState(() {
              _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
              _selectedDate = null;
            });
          },
          icon: const Icon(Icons.chevron_left_rounded, color: AppTokens.outline),
        ),
        Container(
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
            _monthLabel(_selectedMonth),
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurface,
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            setState(() {
              _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
              _selectedDate = null;
            });
          },
          icon: const Icon(Icons.chevron_right_rounded, color: AppTokens.outline),
        ),
      ],
    );
  }

  // ─── Segmented Toggle ───

  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTokens.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final active = _toggleTab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _toggleTab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? AppTokens.surfaceWhite : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: const Color(0xFF000000).withAlpha(15),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    _toggleLabels[i],
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? AppTokens.primary : AppTokens.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ─── Calendar Grid ───

  Widget _buildCalendarGrid(Map<int, double> dayIncome, Map<int, double> dayExpense) {
    final daysInMonth = _daysInMonth(_selectedMonth);
    final offset = _firstDayOffset(_selectedMonth);

    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        children: [
          // Day headers
          Row(
            children: _dayHeaders.map((d) {
              final isSunday = d == 'Min';
              return Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSunday ? AppTokens.statusCritical : AppTokens.outline,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          // Day cells
          ..._buildCalendarRows(daysInMonth, offset, dayIncome, dayExpense),
        ],
      ),
    );
  }

  List<Widget> _buildCalendarRows(
    int daysInMonth,
    int offset,
    Map<int, double> dayIncome,
    Map<int, double> dayExpense,
  ) {
    final rows = <Widget>[];
    final totalCells = offset + daysInMonth;
    final totalRows = (totalCells / 7).ceil();

    for (int row = 0; row < totalRows; row++) {
      final cells = <Widget>[];
      for (int col = 0; col < 7; col++) {
        final cellIndex = row * 7 + col;
        final dayNum = cellIndex - offset + 1;

        if (dayNum < 1 || dayNum > daysInMonth) {
          cells.add(const Expanded(child: SizedBox(height: 56)));
        } else {
          final date = DateTime(_selectedMonth.year, _selectedMonth.month, dayNum);
          final isSunday = col == 0;
          final today = _isToday(date);
          final selected = _isSelected(date);
          final income = dayIncome[dayNum] ?? 0;
          final expense = dayExpense[dayNum] ?? 0;

          // Decide which amount to show based on toggle
          double? showAmount;
          Color? amountColor;
          if (_toggleTab == 0 && expense > 0) {
            showAmount = expense;
            amountColor = AppTokens.statusCritical;
          } else if (_toggleTab == 1 && income > 0) {
            showAmount = income;
            amountColor = AppTokens.statusSafe;
          } else if (_toggleTab == 2) {
            if (income > 0 || expense > 0) {
              showAmount = income - expense;
              amountColor = showAmount >= 0 ? AppTokens.statusSafe : AppTokens.statusCritical;
            }
          }

          cells.add(
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() {
                  _selectedDate = _isSelected(date) ? null : date;
                }),
                child: Container(
                  height: 56,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTokens.surfaceVariant
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF000000).withAlpha(15),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Day number
                      Container(
                        width: 26,
                        height: 26,
                        decoration: today
                            ? const BoxDecoration(
                                color: AppTokens.primary,
                                shape: BoxShape.circle,
                              )
                            : null,
                        alignment: Alignment.center,
                        child: Text(
                          '$dayNum',
                          style: AppTypography.bodyMd.copyWith(
                            fontSize: 14,
                            fontWeight: today ? FontWeight.w700 : FontWeight.w500,
                            color: today
                                ? AppTokens.onPrimary
                                : isSunday
                                    ? AppTokens.statusCritical
                                    : AppTokens.onSurface,
                          ),
                        ),
                      ),
                      // Amount label
                      if (showAmount != null)
                        Text(
                          _shortCurrency(showAmount.abs()),
                          style: TextStyle(fontFamily: 'JetBrains Mono',
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: amountColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
      }
      rows.add(Row(children: cells));
      if (row < totalRows - 1) rows.add(const SizedBox(height: 2));
    }
    return rows;
  }

  // ─── Monthly Summary Card ───

  Widget _buildMonthlySummary(double income, double expense, double saldo) {
    final monthName = DateFormat('MMMM', 'id_ID').format(_selectedMonth);
    final displayMonth = monthName[0].toUpperCase() + monthName.substring(1);
    final total = income + expense;
    final progressValue = total > 0 ? (expense / total).clamp(0.0, 1.0) : 0.0;

    return Container(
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
            'Ringkasan $displayMonth',
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: AppTokens.surfaceVariant),
          const SizedBox(height: 16),
          // Pemasukan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pemasukan',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              Text(
                _currency(income),
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.statusSafe,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Pengeluaran
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pengeluaran',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              Text(
                _currency(expense),
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.statusCritical,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: AppTokens.surfaceVariant),
          const SizedBox(height: 16),
          // Sisa Saldo
          Text(
            'Sisa Saldo',
            style: TextStyle(fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTokens.outline,
              letterSpacing: 0.05,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _currency(saldo),
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppTokens.primary,
            ),
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 10,
              backgroundColor: AppTokens.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(
                progressValue > 0.9
                    ? AppTokens.statusCritical
                    : progressValue > 0.7
                        ? AppTokens.statusCaution
                        : AppTokens.statusSafe,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${(progressValue * 100).toStringAsFixed(0)}% pengeluaran',
              style: TextStyle(fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Selected Date Header ───

  Widget _buildSelectedDateHeader() {
    final dayName = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate!);
    final displayDay = dayName[0].toUpperCase() + dayName.substring(1);

    return Text(
      displayDay,
      style: TextStyle(fontFamily: 'Sora',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppTokens.onSurface,
      ),
    );
  }

  // ─── Empty Date Card ───

  Widget _buildEmptyDateCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Center(
        child: Text(
          'Tidak ada transaksi di tanggal ini',
          style: TextStyle(fontFamily: 'Hanken Grotesk',
            fontSize: 14,
            color: AppTokens.outline,
          ),
        ),
      ),
    );
  }

  // ─── Transaction Tile ───

  Widget _buildTransactionTile(Transaction t) {
    final isIncome = t.type == 'pemasukan';
    final color = isIncome ? AppTokens.statusSafe : AppTokens.statusCritical;
    final bgColor = isIncome
        ? AppTokens.statusSafe.withAlpha(25)
        : AppTokens.statusCritical.withAlpha(25);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withAlpha(10),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.deskripsi.isNotEmpty ? t.deskripsi : t.kategori,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${t.kategori} • ${DateFormat('HH:mm').format(t.timestamp)}',
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.outline,
                    letterSpacing: 0.05,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'}${_currency(t.nominal)}',
            style: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
