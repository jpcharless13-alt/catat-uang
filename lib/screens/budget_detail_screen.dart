// lib/screens/budget_detail_screen.dart

import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/screens/add_edit_budget_screen.dart';
import 'package:catat_uang/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

/// Layar detail budget:
/// - Progress bar (terpakai vs sisa)
/// - Flexibility indicator
/// - Carry over info
/// - Warning kalau hampir habis
/// - Chart pengeluaran per kategori dalam budget ini
class BudgetDetailScreen extends StatefulWidget {
  final Budget budget;
  final List<Transaction> transactions;

  const BudgetDetailScreen({
    super.key,
    required this.budget,
    required this.transactions,
  });

  @override
  State<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends State<BudgetDetailScreen> {
  late Budget _budget;

  @override
  void initState() {
    super.initState();
    _budget = widget.budget;
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final dateFormat = DateFormat('d MMM yyyy', 'id_ID');

    final now = DateTime.now();
    final awalBulan = DateTime(now.year, now.month, 1);
    final akhirBulan = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    // Filter transaksi sesuai budget
    final budgetTransactions = widget.transactions
        .where((t) =>
            t.type == 'pengeluaran' &&
            t.kategori == _budget.kategori &&
            t.timestamp.isAfter(awalBulan) &&
            t.timestamp.isBefore(akhirBulan))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final totalTerpakai =
        budgetTransactions.fold(0.0, (sum, t) => sum + t.nominal);
    final carryOver = _budget.carryOverAmount ?? 0;
    final effectiveBudget = _budget.totalAnggaran + carryOver;
    final sisa = effectiveBudget - totalTerpakai;
    final persen = effectiveBudget > 0
        ? (totalTerpakai / effectiveBudget).clamp(0.0, 2.0)
        : 0.0;

    // Flexibility
    final flexPercent = _budget.flexibilityPercent ?? 10.0;
    final flexAmount = _budget.totalAnggaran * flexPercent / 100;
    final isOverBudget = totalTerpakai > _budget.totalAnggaran;
    final isOverFlexibility =
        totalTerpakai > _budget.totalAnggaran + flexAmount;

    // Warna
    Color progressColor;
    if (persen < 0.5) {
      progressColor = Colors.green;
    } else if (persen < 0.8) {
      progressColor = Colors.orange;
    } else if (persen < 1.0) {
      progressColor = Colors.deepOrange;
    } else {
      progressColor = Colors.red;
    }

    // Breakdown per hari
    final daysPassed = now.difference(awalBulan).inDays + 1;
    final dailyAvg = daysPassed > 0 ? totalTerpakai / daysPassed : 0.0;
    final daysLeftInMonth = akhirBulan.difference(now).inDays;
    final projectedTotal = totalTerpakai + (dailyAvg * daysLeftInMonth);

    return Scaffold(
      appBar: AppBar(
        title: Text(_budget.kategori),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Budget',
            onPressed: () async {
              final result = await Navigator.of(context).push<Budget>(
                MaterialPageRoute(
                  builder: (context) => AddEditBudgetScreen(
                    budget: _budget,
                    expenseCategories: [_budget.kategori],
                  ),
                ),
              );
              if (result != null) {
                setState(() {
                  _budget = result;
                });
                // Update di Hive
                final budgetBox = Hive.box<Budget>('budgets');
                await budgetBox.put(result.id, result);
                // Update di API
                ApiService.updateBudget(result.id, {
                  'kategori': result.kategori,
                  'totalAnggaran': result.totalAnggaran,
                  'periode': result.periode,
                  'tanggalMulai': result.tanggalMulai.toIso8601String(),
                });
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Progress section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Circular progress
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 140,
                          height: 140,
                          child: CircularProgressIndicator(
                            value: persen.clamp(0.0, 1.0),
                            strokeWidth: 12,
                            backgroundColor: progressColor.withAlpha(40),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(progressColor),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(persen * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: progressColor,
                              ),
                            ),
                            Text(
                              'terpakai',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Detail rows
                  _DetailRow(
                    label: 'Anggaran',
                    value: formatCurrency.format(_budget.totalAnggaran),
                    icon: Icons.account_balance_wallet,
                  ),
                  if (carryOver > 0)
                    _DetailRow(
                      label: 'Carry Over',
                      value: '+ ${formatCurrency.format(carryOver)}',
                      icon: Icons.arrow_forward,
                      valueColor: Colors.blue,
                    ),
                  _DetailRow(
                    label: 'Total Efektif',
                    value: formatCurrency.format(effectiveBudget),
                    icon: Icons.layers,
                    isBold: true,
                  ),
                  const Divider(),
                  _DetailRow(
                    label: 'Terpakai',
                    value: formatCurrency.format(totalTerpakai),
                    icon: Icons.shopping_cart,
                    valueColor: Colors.red,
                  ),
                  _DetailRow(
                    label: 'Sisa',
                    value: formatCurrency.format(sisa < 0 ? 0 : sisa),
                    icon: Icons.savings,
                    valueColor: sisa < 0 ? Colors.red : Colors.green,
                    isBold: true,
                  ),
                  if (sisa < 0)
                    _DetailRow(
                      label: 'Over Budget',
                      value: formatCurrency.format(sisa.abs()),
                      icon: Icons.warning,
                      valueColor: Colors.red,
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Flexibility indicator
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.tune,
                          size: 18, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Fleksibilitas: ${flexPercent.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Boleh over sampai ${formatCurrency.format(_budget.totalAnggaran + flexAmount)}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: isOverFlexibility ? 1.0 : persen.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.blue.shade100,
                      valueColor: AlwaysStoppedAnimation(
                        isOverFlexibility ? Colors.red : Colors.blue,
                      ),
                    ),
                  ),
                  if (isOverBudget && !isOverFlexibility) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Over budget, masih dalam toleransi fleksibilitas.',
                      style: TextStyle(
                          fontSize: 11, color: Colors.orange.shade700),
                    ),
                  ],
                  if (isOverFlexibility) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Melebihi batas fleksibilitas!',
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Prediksi
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_graph,
                          size: 18, color: Colors.orange.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Prediksi Akhir Bulan',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rata-rata harian: ${formatCurrency.format(dailyAvg)}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Proyeksi akhir bulan: ${formatCurrency.format(projectedTotal)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: projectedTotal > _budget.totalAnggaran
                          ? Colors.red
                          : Colors.green,
                    ),
                  ),
                  if (projectedTotal > _budget.totalAnggaran) ...[
                    const SizedBox(height: 4),
                    Text(
                      '⚠️ Kalau pola ini berlanjut, budget akan terlampaui.',
                      style: TextStyle(
                          fontSize: 11, color: Colors.red.shade700),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Daftar transaksi
          Text(
            'Transaksi Bulan Ini (${budgetTransactions.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (budgetTransactions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Belum ada transaksi untuk kategori ini bulan ini.',
                style: TextStyle(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            )
          else
            ...budgetTransactions.map((t) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red.shade50,
                    child:
                        Icon(Icons.arrow_upward, color: Colors.red, size: 18),
                  ),
                  title: Text(
                    t.deskripsi.isNotEmpty ? t.deskripsi : t.kategori,
                    style: const TextStyle(fontSize: 14),
                  ),
                  subtitle: Text(
                    dateFormat.format(t.timestamp),
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  trailing: Text(
                    formatCurrency.format(t.nominal),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  dense: true,
                )),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;
  final bool isBold;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade500),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
