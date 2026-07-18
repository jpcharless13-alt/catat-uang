// lib/screens/transaction_list_screen.dart
// Transaction List — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/screens/transaction_screen.dart';
import 'package:catat_uang/services/transaction_processing_service.dart';
import 'package:catat_uang/services/api_service.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  // ─── State ───
  String _filterType = 'Semua';
  String _searchQuery = '';
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ─── Helpers ───

  static final _fmtCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  bool _isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// Filter + sort transactions for current state.
  List<Transaction> _filterTransactions(Box<Transaction> box) {
    final all = box.values.where((t) {
      // Month filter
      if (!_isSameMonth(t.timestamp, _selectedMonth)) return false;
      // Type filter
      if (_filterType != 'Semua') {
        final match = _filterType == 'Pemasukan'
            ? 'pemasukan'
            : _filterType == 'Pengeluaran'
                ? 'pengeluaran'
                : 'transfer';
        if (t.type != match) return false;
      }
      // Search filter — keyword & nominal
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.trim();

        // Nominal search: >X, <X, >=X, <=X, =X
        final nominalOp = RegExp(r'^(>=|<=|>|<|=)\s*(\d+)$').firstMatch(q);
        if (nominalOp != null) {
          final op = nominalOp.group(1)!;
          final value = double.tryParse(nominalOp.group(2)!) ?? 0;
          bool match = false;
          switch (op) {
            case '>':
              match = t.nominal > value;
              break;
            case '>=':
              match = t.nominal >= value;
              break;
            case '<':
              match = t.nominal < value;
              break;
            case '<=':
              match = t.nominal <= value;
              break;
            case '=':
              match = t.nominal == value;
              break;
          }
          if (!match) return false;
        } else {
          // Keyword search
          final ql = q.toLowerCase();
          if (!t.kategori.toLowerCase().contains(ql) &&
              !t.deskripsi.toLowerCase().contains(ql) &&
              !(t.tags?.any((tag) => tag.toLowerCase().contains(ql)) ?? false)) {
            return false;
          }
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all;
  }

  /// Group transactions by calendar date.
  Map<DateTime, List<Transaction>> _groupByDate(List<Transaction> txns) {
    final map = <DateTime, List<Transaction>>{};
    for (final t in txns) {
      final dateKey = DateTime(t.timestamp.year, t.timestamp.month, t.timestamp.day);
      map.putIfAbsent(dateKey, () => []).add(t);
    }
    return map;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta, 1);
    });
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020, 1),
      lastDate: DateTime(2035, 12),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() => _selectedMonth = DateTime(picked.year, picked.month, 1));
    }
  }

  // ─── Navigation ───

  void _navigateToAdd() async {
    final result = await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const TransactionScreen(),
    ));

    if (result != null && result is Transaction) {
      final box = Hive.box<Transaction>('transactions');
      await box.add(result);
      await TransactionProcessingService.updateAccountBalances(result);
      await TransactionProcessingService.updateFinancialGoalProgress(result);
      await TransactionProcessingService.updateDebtLoanPaymentStatus(result);
      ApiService.createTransaction({
        'id': result.id,
        'type': result.type,
        'kategori': result.kategori,
        'nominal': result.nominal,
        'deskripsi': result.deskripsi,
        'timestamp': result.timestamp.toIso8601String(),
        'fromAccountId': result.fromAccountId,
        'toAccountId': result.toAccountId,
        'tags': result.tags,
      });
    }
  }

  void _navigateToEdit(Transaction t) async {
    final result = await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => TransactionScreen(transaction: t),
    ));

    if (result != null && result is Transaction) {
      final box = Hive.box<Transaction>('transactions');
      // Revert old effects
      await TransactionProcessingService.updateAccountBalances(
          t.copyWith(nominal: -t.nominal));
      await TransactionProcessingService.updateFinancialGoalProgress(
          t.copyWith(nominal: -t.nominal));
      await TransactionProcessingService.updateDebtLoanPaymentStatus(
          t.copyWith(nominal: -t.nominal));
      // Apply new
      await TransactionProcessingService.updateAccountBalances(result);
      await TransactionProcessingService.updateFinancialGoalProgress(result);
      await TransactionProcessingService.updateDebtLoanPaymentStatus(result);
      // Update in Hive
      final map = box.toMap();
      final key = map.keys.firstWhere(
          (k) => map[k]!.id == result.id, orElse: () => null);
      if (key != null) await box.put(key, result);
    }
  }

  // ─── Build ───

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.background,
      appBar: AppBar(
        title: Text(
          'Catat Uang',
          style: TextStyle(fontFamily: 'Sora',
            color: AppTokens.primary,
            fontWeight: FontWeight.w700,
            fontSize: 24,
          ),
        ),
        backgroundColor: AppTokens.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Transaction>('transactions').listenable(),
        builder: (context, Box<Transaction> box, _) {
          final filtered = _filterTransactions(box);
          final grouped = _groupByDate(filtered);

          // Summary totals
          double totalIncome = 0;
          double totalExpense = 0;
          for (final t in filtered) {
            if (t.type == 'pemasukan') totalIncome += t.nominal;
            if (t.type == 'pengeluaran') totalExpense += t.nominal;
          }

          return Column(
            children: [
              // ─── Search Bar ───
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: TextField(
                  controller: _searchController,
                  style: AppTypography.bodyMd.copyWith(color: AppTokens.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Cari transaksi atau nominal (>50000)...',
                    hintStyle: AppTypography.bodyMd.copyWith(
                      color: AppTokens.outlineVariant,
                    ),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppTokens.outlineVariant),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            color: AppTokens.outlineVariant,
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTokens.surfaceContainerLow,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                      borderSide:
                          const BorderSide(color: AppTokens.primary, width: 2),
                    ),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),

              // ─── Filter Chips ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final label in ['Semua', 'Pemasukan', 'Pengeluaran', 'Transfer'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChipCustom(
                            label: label,
                            isActive: _filterType == label,
                            onTap: () => setState(() => _filterType = label),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ─── Month Selector & Summary ───
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: month selector
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bulan Ini',
                            style: AppTypography.labelMono.copyWith(
                              color: AppTokens.outline,
                            ),
                          ),
                          const SizedBox(height: 2),
                          GestureDetector(
                            onTap: _pickMonth,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 28, minHeight: 28),
                                  icon: const Icon(Icons.chevron_left_rounded,
                                      size: 20, color: AppTokens.onSurfaceVariant),
                                  onPressed: () => _shiftMonth(-1),
                                ),
                                Text(
                                  DateFormat.MMMM('id_ID').format(_selectedMonth),
                                  style: AppTypography.headlineMd.copyWith(
                                    color: AppTokens.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.keyboard_arrow_down_rounded,
                                    size: 18, color: AppTokens.onSurfaceVariant),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 28, minHeight: 28),
                                  icon: const Icon(Icons.chevron_right_rounded,
                                      size: 20, color: AppTokens.onSurfaceVariant),
                                  onPressed: () => _shiftMonth(1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Right: summary
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${filtered.length} Transaksi',
                          style: AppTypography.labelMono.copyWith(
                            color: AppTokens.outline,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _fmtCurrency.format(totalExpense),
                          style: TextStyle(fontFamily: 'Sora',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.statusCritical,
                            height: 28 / 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ─── Divider ───
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Divider(color: AppTokens.outlineVariant, thickness: 1, height: 1),
              ),

              // ─── Transaction List ───
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_rounded,
                                size: 48, color: AppTokens.outlineVariant),
                            const SizedBox(height: 12),
                            Text(
                              'Tidak ada transaksi',
                              style: AppTypography.bodyMd.copyWith(
                                color: AppTokens.outline,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: grouped.length,
                        itemBuilder: (context, index) {
                          final dateKey = grouped.keys.elementAt(index);
                          final txns = grouped[dateKey]!;
                          return _DateGroup(
                            date: dateKey,
                            transactions: txns,
                            onTap: _navigateToEdit,
                            formatCurrency: _fmtCurrency,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAdd,
        backgroundColor: AppTokens.primary,
        foregroundColor: AppTokens.onPrimary,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Private widgets
// ─────────────────────────────────────────────

class _FilterChipCustom extends StatelessWidget {
  const _FilterChipCustom({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTokens.primary : AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          border: Border.all(
            color: isActive ? AppTokens.primary : AppTokens.outlineVariant,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? AppTokens.onPrimary : AppTokens.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// A date-header with horizontal rules + the card of transactions for that day.
class _DateGroup extends StatelessWidget {
  const _DateGroup({
    required this.date,
    required this.transactions,
    required this.onTap,
    required this.formatCurrency,
  });

  final DateTime date;
  final List<Transaction> transactions;
  final ValueChanged<Transaction> onTap;
  final NumberFormat formatCurrency;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Date header ───
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              const Expanded(
                child: Divider(color: AppTokens.outlineVariant, thickness: 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  dateLabel.toUpperCase(),
                  style: AppTypography.labelMono.copyWith(
                    color: AppTokens.outline,
                    letterSpacing: 0.08,
                  ),
                ),
              ),
              const Expanded(
                child: Divider(color: AppTokens.outlineVariant, thickness: 1),
              ),
            ],
          ),
        ),

        // ─── Card with items ───
        Container(
          decoration: BoxDecoration(
            color: AppTokens.surfaceWhite,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            boxShadow: AppTokens.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < transactions.length; i++) ...[
                _TransactionTile(
                  transaction: transactions[i],
                  onTap: () => onTap(transactions[i]),
                  formatCurrency: formatCurrency,
                ),
                if (i < transactions.length - 1)
                  const Divider(
                    indent: 68,
                    endIndent: 16,
                    color: AppTokens.surfaceVariant,
                    height: 1,
                    thickness: 1,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Single transaction row inside a date group card.
class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.onTap,
    required this.formatCurrency,
  });

  final Transaction transaction;
  final VoidCallback onTap;
  final NumberFormat formatCurrency;

  @override
  Widget build(BuildContext context) {
    final t = transaction;

    // Determine visual from type
    final bool isTransfer = t.type == 'transfer' ||
        (t.fromAccountId != null && t.toAccountId != null);
    final bool isIncome = t.type == 'pemasukan';

    final Color iconBg = isTransfer
        ? AppTokens.tertiaryContainer
        : isIncome
            ? AppTokens.secondaryContainer
            : AppTokens.errorContainer;
    final Color iconFg = isTransfer
        ? AppTokens.onTertiaryContainer
        : isIncome
            ? AppTokens.onSecondaryContainer
            : AppTokens.onErrorContainer;
    final IconData iconData = isTransfer
        ? Icons.swap_horiz_rounded
        : isIncome
            ? Icons.arrow_downward_rounded
            : Icons.arrow_upward_rounded;
    final Color amountColor = isTransfer
        ? AppTokens.tertiary
        : isIncome
            ? AppTokens.statusSafe
            : AppTokens.statusCritical;

    // Account name lookup
    final accounts = Hive.box<Account>('accounts').values.toList();
    String accountName = '';
    if (t.fromAccountId != null) {
      final match = accounts.where((a) => a.id == t.fromAccountId);
      if (match.isNotEmpty) accountName = match.first.namaAkun;
    }
    if (accountName.isEmpty && t.fromAccountId != null) {
      accountName = t.fromAccountId!;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, size: 20, color: iconFg),
            ),
            const SizedBox(width: 12),

            // Name + account + tag
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.kategori.isNotEmpty ? t.kategori : t.deskripsi,
                    style: AppTypography.headlineMd.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (accountName.isNotEmpty)
                        Text(
                          accountName,
                          style: AppTypography.labelMono.copyWith(
                            color: AppTokens.outline,
                            fontSize: 11,
                          ),
                        ),
                      if (t.tags != null && t.tags!.isNotEmpty) ...[
                        if (accountName.isNotEmpty)
                          Text('  ·  ',
                              style: AppTypography.labelMono.copyWith(
                                  color: AppTokens.outlineVariant, fontSize: 11)),
                        Expanded(
                          child: Text(
                            t.tags!.map((tag) => '#$tag').join(' '),
                            style: AppTypography.labelMono.copyWith(
                              fontSize: 11,
                              color: AppTokens.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Amount
            Text(
              '${isIncome ? '+' : isTransfer ? '' : '-'}${formatCurrency.format(t.nominal)}',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
