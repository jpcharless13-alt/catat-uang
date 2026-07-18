// lib/screens/budget_screen.dart
// Budget Management — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/category_model.dart';
import 'package:catat_uang/screens/add_edit_budget_screen.dart';
import 'package:catat_uang/services/api_service.dart';
import 'package:catat_uang/widgets/bottom_nav_with_fab.dart';

class BudgetScreen extends StatefulWidget {
  final List<Budget>? budgets;
  final List<Transaction>? transactions;
  final List<Category>? categories;
  final Function(List<Budget>)? onUpdate;

  const BudgetScreen({
    super.key,
    this.budgets,
    this.transactions,
    this.categories,
    this.onUpdate,
  });

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  int _navIndex = 4;

  // ─── Currency formatter ───
  String _fmtCurrency(double amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  // ─── Category icon mapping ───
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
      case 'makan':
      case 'makanan & minuman':
        return Icons.restaurant_rounded;
      case 'transportasi':
      case 'transport':
        return Icons.directions_car_rounded;
      case 'belanja':
      case 'belanja bulanan':
        return Icons.shopping_bag_rounded;
      case 'hiburan':
        return Icons.movie_rounded;
      case 'kesehatan':
        return Icons.health_and_safety_rounded;
      case 'tagihan':
      case 'tagihan & utilitas':
        return Icons.receipt_long_rounded;
      case 'gaji':
      case 'pemasukan':
        return Icons.payments_rounded;
      case 'pendidikan':
        return Icons.school_rounded;
      case 'pakaian':
        return Icons.checkroom_rounded;
      default:
        return Icons.more_horiz_rounded;
    }
  }

  // ─── Compute total spent for a budget in the selected month ───
  double _hitungTerpakai(Budget budget, List<Transaction> transactions) {
    final start = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final end = DateTime(_currentMonth.year, _currentMonth.month + 1, 0, 23, 59, 59);

    return transactions
        .where((t) =>
            t.type == 'pengeluaran' &&
            t.kategori == budget.kategori &&
            !t.timestamp.isBefore(start) &&
            !t.timestamp.isAfter(end))
        .fold(0.0, (sum, t) => sum + t.nominal);
  }

  // ─── Navigate to AddEditBudgetScreen ───
  Future<void> _navigateToAddEdit({Budget? budget, List<Transaction>? transactions, List<Category>? categories}) async {
    // Build expense category list
    final budgetBox = Hive.box<Budget>('budgets');
    final txBox = Hive.box<Transaction>('transactions');
    final catBox = Hive.box<Category>('categories');

    final allBudgetCats = budgetBox.values.map((b) => b.kategori).toSet();
    final allTxCats = txBox.values.where((t) => t.type == 'pengeluaran').map((t) => t.kategori).toSet();
    final allDefCats = catBox.values.where((c) => c.tipeDefault == 'pengeluaran').map((c) => c.namaKategori).toSet();

    final expenseCategories = {...allBudgetCats, ...allTxCats, ...allDefCats}.toList()..sort();

    final result = await Navigator.of(context).push<Budget>(
      MaterialPageRoute(
        builder: (_) => AddEditBudgetScreen(
          budget: budget,
          expenseCategories: expenseCategories,
        ),
      ),
    );

    if (result != null) {
      final data = {
        'id': result.id,
        'kategori': result.kategori,
        'totalAnggaran': result.totalAnggaran,
        'periode': result.periode,
        'tanggalMulai': result.tanggalMulai.toIso8601String(),
        'period_type': result.periodType,
        'flexibility_percent': result.flexibilityPercent,
        'allow_carry_over': result.allowCarryOver,
        'max_carry_over_amount': result.maxCarryOverAmount,
        'notification_enabled': result.notificationEnabled,
      };
      await budgetBox.put(result.id, result);
      if (budget == null) {
        await ApiService.createBudget(data);
      } else {
        await ApiService.updateBudget(result.id, data);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Anggaran ${result.kategori} berhasil ${budget == null ? "ditambahkan" : "diperbarui"}.'),
          backgroundColor: AppTokens.statusSafe,
        ),
      );
    }
  }

  // ─── Delete budget ───
  void _deleteBudget(String id) async {
    final budgetBox = Hive.box<Budget>('budgets');
    await budgetBox.delete(id);
    await ApiService.deleteBudget(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Anggaran berhasil dihapus.'),
        backgroundColor: AppTokens.statusCritical,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.backgroundFaint,
      body: CustomScrollView(
        slivers: [
          // ─── App Bar ───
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

          // ─── Main Content ───
          SliverToBoxAdapter(
            child: ValueListenableBuilder<Box<Transaction>>(
              valueListenable: Hive.box<Transaction>('transactions').listenable(),
              builder: (context, txBox, _) {
                final transactions = txBox.values.toList();

                return ValueListenableBuilder<Box<Budget>>(
                  valueListenable: Hive.box<Budget>('budgets').listenable(),
                  builder: (context, budgetsBox, __) {
                    final budgets = budgetsBox.values.toList();
                    budgets.sort((a, b) => a.kategori.compareTo(b.kategori));

                    // Compute totals
                    double totalBudget = 0;
                    double totalTerpakai = 0;
                    for (final b in budgets) {
                      totalBudget += b.totalAnggaran;
                      totalTerpakai += _hitungTerpakai(b, transactions);
                    }
                    final totalSisa = totalBudget - totalTerpakai;
                    final totalPercent = totalBudget > 0
                        ? (totalTerpakai / totalBudget).clamp(0.0, 2.0)
                        : 0.0;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.containerMargin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),

                          // ─── Month Selector ───
                          _buildMonthSelector(),
                          const SizedBox(height: AppTokens.sectionGap),

                          // ─── Total Budget Card ───
                          _buildTotalBudgetCard(totalBudget, totalTerpakai, totalSisa, totalPercent),
                          const SizedBox(height: AppTokens.sectionGap),

                          // ─── AI Insights ───
                          _buildAiInsights(budgets, transactions, totalPercent),
                          const SizedBox(height: AppTokens.sectionGap),

                          // ─── Section Header ───
                          Text(
                            'Anggaran per Kategori',
                            style: TextStyle(fontFamily: 'Sora',
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppTokens.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppTokens.stackGap),

                          // ─── Per-Category Budget Cards ───
                          if (budgets.isEmpty)
                            _buildEmptyState()
                          else
                            ...budgets.map((budget) {
                              final terpakai = _hitungTerpakai(budget, transactions);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: AppTokens.stackGap),
                                child: _buildCategoryBudgetCard(budget, terpakai),
                              );
                            }),

                          const SizedBox(height: AppTokens.stackGap),

                          // ─── Tambah Kategori Button ───
                          _buildTambahButton(),
                          const SizedBox(height: 100), // Bottom nav padding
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
      bottomNavigationBar: BottomNavWithFab(
        currentIndex: _navIndex,
        onTap: (index) {
          setState(() => _navIndex = index);
        },
        onFabTap: () {
          _navigateToAddEdit();
        },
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

  // ─── Total Budget Card ───
  Widget _buildTotalBudgetCard(
    double totalBudget,
    double totalTerpakai,
    double totalSisa,
    double totalPercent,
  ) {
    final percentDisplay = (totalPercent * 100).toInt();
    final isOver = totalPercent > 1.0;
    final isCaution = totalPercent >= 0.7 && !isOver;
    final barColor = isOver
        ? AppTokens.statusCritical
        : isCaution
            ? AppTokens.statusCaution
            : AppTokens.statusSafe;

    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Stack(
        children: [
          // Decorative blob — primary at 5% opacity
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: AppTokens.primary.withAlpha(13), // ~5% opacity
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Header row ───
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Budget',
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.outline,
                    ),
                  ),
                  if (isCaution || isOver)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: barColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                      ),
                      child: Text(
                        isOver ? 'OVER BUDGET' : '$percentDisplay% USED',
                        style: TextStyle(fontFamily: 'JetBrains Mono',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: barColor,
                          letterSpacing: 0.05,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // ─── Amount display ───
              Text(
                _fmtCurrency(totalBudget),
                style: AppTypography.displayFinancialMobile.copyWith(
                  color: AppTokens.onSurface,
                ),
              ),
              const SizedBox(height: 20),

              // ─── Big Progress Bar ───
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                child: LinearProgressIndicator(
                  value: totalPercent.clamp(0.0, 1.0),
                  minHeight: 14,
                  backgroundColor: AppTokens.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              ),
              const SizedBox(height: 12),

              // ─── Terpakai / Sisa labels ───
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Terpakai',
                        style: TextStyle(fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTokens.outline,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _fmtCurrency(totalTerpakai),
                        style: TextStyle(fontFamily: 'Hanken Grotesk',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: barColor,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Sisa',
                        style: TextStyle(fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTokens.outline,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _fmtCurrency(totalSisa > 0 ? totalSisa : 0),
                        style: TextStyle(fontFamily: 'Hanken Grotesk',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: totalSisa >= 0 ? AppTokens.statusSafe : AppTokens.statusCritical,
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
    );
  }

  // ─── AI Insights Section ───
  Widget _buildAiInsights(List<Budget> budgets, List<Transaction> transactions, double totalPercent) {
    final insight = _generateInsight(budgets, transactions, totalPercent);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.inverseSurface,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTokens.inverseOnSurface.withAlpha(25),
              borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: AppTokens.inverseOnSurface,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Insight',
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.inverseOnSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    color: AppTokens.inverseOnSurface.withAlpha(204),
                    height: 20 / 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Generate contextual insight text based on budget data.
  String _generateInsight(List<Budget> budgets, List<Transaction> transactions, double totalPercent) {
    if (budgets.isEmpty) {
      return 'Kamu belum punya anggaran. Yuk buat anggaran pertama supaya pengeluaran lebih terkontrol!';
    }

    // Find categories that are over budget
    final overBudgetList = <String>[];
    final cautionList = <String>[];
    for (final b in budgets) {
      final terpakai = _hitungTerpakai(b, transactions);
      final pct = b.totalAnggaran > 0 ? terpakai / b.totalAnggaran : 0.0;
      if (pct > 1.0) {
        overBudgetList.add(b.kategori);
      } else if (pct >= 0.7) {
        cautionList.add(b.kategori);
      }
    }

    if (overBudgetList.isNotEmpty) {
      return 'Hati-hati! Kategori ${overBudgetList.join(", ")} sudah melewati batas anggaran. Coba kurangi pengeluaran di sisa bulan ini.';
    }
    if (totalPercent >= 0.7) {
      return 'Pengeluaranmu sudah ${(totalPercent * 100).toInt()}% dari total budget. ${cautionList.isNotEmpty ? "Perhatikan kategori ${cautionList.join(", ")}." : "Pertahankan agar tetap di bawah batas."}';
    }
    if (totalPercent >= 0.4) {
      return 'Budget bulan ini masih aman di ${(totalPercent * 100).toInt()}%. Pertahanin pola belanja kamu sekarang!';
    }
    return 'Masih awal bulan dan budget kamu baru terpakai ${(totalPercent * 100).toInt()}%. Bagus! Tetap bijak ya.';
  }

  // ─── Per-Category Budget Card ───
  Widget _buildCategoryBudgetCard(Budget budget, double terpakai) {
    final percent = budget.totalAnggaran > 0
        ? (terpakai / budget.totalAnggaran).clamp(0.0, 2.0)
        : 0.0;
    final isOver = percent > 1.0;
    final isCaution = percent >= 0.7 && !isOver;
    final sisa = budget.totalAnggaran - terpakai;

    final barColor = isOver
        ? AppTokens.statusCritical
        : isCaution
            ? AppTokens.statusCaution
            : AppTokens.statusSafe;

    return GestureDetector(
      onTap: () {
        _showBudgetOptions(budget);
      },
      child: Container(
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        decoration: BoxDecoration(
          color: isOver ? AppTokens.errorContainer.withAlpha(128) : AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          boxShadow: AppTokens.cardShadow,
          border: isOver
              ? Border(
                  right: BorderSide(color: AppTokens.statusCritical, width: 5),
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Top row: icon + name + percentage ───
            Row(
              children: [
                // Icon circle
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isOver
                        ? AppTokens.statusCritical.withAlpha(25)
                        : AppTokens.primaryFixed.withAlpha(100),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getCategoryIcon(budget.kategori),
                    color: isOver ? AppTokens.statusCritical : AppTokens.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                // Name
                Expanded(
                  child: Text(
                    budget.kategori,
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onSurface,
                    ),
                  ),
                ),
                // Percentage badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: barColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  ),
                  child: Text(
                    '${(percent * 100).toInt()}%',
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: barColor,
                      letterSpacing: 0.05,
                    ),
                  ),
                ),
                // OVER badge
                if (isOver) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTokens.statusCritical,
                      borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                    ),
                    child: Text(
                      'OVER',
                      style: TextStyle(fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.onError,
                        letterSpacing: 0.05,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // ─── Progress bar ───
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              child: LinearProgressIndicator(
                value: percent.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: AppTokens.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            const SizedBox(height: 12),

            // ─── Amount labels ───
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_fmtCurrency(terpakai)} / ${_fmtCurrency(budget.totalAnggaran)}',
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.onSurfaceVariant,
                  ),
                ),
                Text(
                  isOver
                      ? 'Lebih ${_fmtCurrency(-sisa)}'
                      : 'Sisa ${_fmtCurrency(sisa)}',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isOver ? AppTokens.statusCritical : AppTokens.statusSafe,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ───
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTokens.primaryFixed.withAlpha(80),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                size: 48,
                color: AppTokens.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada anggaran',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTokens.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Buat anggaran pertamamu agar\npengeluaran lebih terkontrol.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 14,
                color: AppTokens.outline,
                height: 20 / 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Tambah Kategori Button ───
  Widget _buildTambahButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () => _navigateToAddEdit(),
        icon: const Icon(Icons.add_rounded, size: 22),
        label: Text(
          'Tambah Kategori',
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: AppTokens.onPrimary,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
        ),
      ),
    );
  }

  // ─── Budget Options Bottom Sheet ───
  void _showBudgetOptions(Budget budget) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.radiusXl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTokens.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  budget.kategori,
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.edit_rounded, color: AppTokens.primary),
                title: Text(
                  'Edit Anggaran',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',fontSize: 16),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateToAddEdit(budget: budget);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_rounded, color: AppTokens.statusCritical),
                title: Text(
                  'Hapus Anggaran',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 16,
                    color: AppTokens.statusCritical,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete(budget);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Delete Confirmation Dialog ───
  void _confirmDelete(Budget budget) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        title: Text(
          'Hapus Anggaran',
          style: TextStyle(fontFamily: 'Sora',fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Yakin ingin menghapus anggaran "${budget.kategori}"?',
          style: TextStyle(fontFamily: 'Hanken Grotesk',fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: TextStyle(fontFamily: 'Hanken Grotesk',color: AppTokens.outline),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteBudget(budget.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTokens.statusCritical,
              foregroundColor: AppTokens.onError,
            ),
            child: Text(
              'Hapus',
              style: TextStyle(fontFamily: 'Hanken Grotesk',fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
