// lib/widgets/budget_analytics.dart

import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget analytics untuk budget:
/// - Perbandingan budget vs aktual per kategori
/// - Tren pengeluaran per budget
/// - Prediksi kapan budget habis
class BudgetAnalytics extends StatelessWidget {
  final List<Budget> budgets;
  final List<Transaction> transactions;

  const BudgetAnalytics({
    super.key,
    required this.budgets,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    if (budgets.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Belum ada data budget untuk dianalisis.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final now = DateTime.now();
    final awalBulan = DateTime(now.year, now.month, 1);
    final akhirBulan = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    // Hitung data per budget
    final budgetData = budgets.map((b) {
      final terpakai = transactions
          .where((t) =>
              t.type == 'pengeluaran' &&
              t.kategori == b.kategori &&
              t.timestamp.isAfter(awalBulan) &&
              t.timestamp.isBefore(akhirBulan))
          .fold(0.0, (sum, t) => sum + t.nominal);

      // Hitung pengeluaran harian rata-rata (dari awal bulan sampai sekarang)
      final daysPassed = now.difference(awalBulan).inDays + 1;
      final dailyAvg = daysPassed > 0 ? terpakai / daysPassed : 0.0;

      // Prediksi: kapan budget habis?
      final sisa = b.totalAnggaran - terpakai;
      final daysLeft = dailyAvg > 0 ? (sisa / dailyAvg).ceil() : 999;
      final predictedEndDate =
          daysLeft < 999 ? now.add(Duration(days: daysLeft)) : null;

      return _BudgetAnalysisData(
        budget: b,
        terpakai: terpakai,
        dailyAvg: dailyAvg,
        predictedEndDate: predictedEndDate,
        persen: b.totalAnggaran > 0
            ? (terpakai / b.totalAnggaran * 100).clamp(0, 999)
            : 0,
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prediksi card
        if (budgetData.any((d) =>
            d.predictedEndDate != null &&
            d.predictedEndDate!.isBefore(DateTime(
                now.year, now.month + 1, 1)))) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Icon(Icons.auto_graph, size: 16, color: Colors.orange.shade700),
                const SizedBox(width: 6),
                Text(
                  'Prediksi Pengeluaran',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
          ),
          ...budgetData
              .where((d) =>
                  d.predictedEndDate != null &&
                  d.predictedEndDate!.isBefore(DateTime(
                      now.year, now.month + 1, 1)))
              .map((d) => _buildPredictionCard(d)),
        ],

        // Perbandingan bar chart sederhana
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Icon(Icons.bar_chart, size: 16, color: Colors.blue.shade700),
              const SizedBox(width: 6),
              Text(
                'Budget vs Aktual',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
        ),
        ...budgetData.map((d) => _buildComparisonBar(d)),

        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPredictionCard(_BudgetAnalysisData data) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final dateFormat = DateFormat('d MMM', 'id_ID');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.trending_up, color: Colors.orange.shade700, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.budget.kategori,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Kalau pola ini berlanjut, budget habis tanggal ${dateFormat.format(data.predictedEndDate!)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.orange.shade800,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${data.persen.toStringAsFixed(0)}%',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade700,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonBar(_BudgetAnalysisData data) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final ratio = data.budget.totalAnggaran > 0
        ? (data.terpakai / data.budget.totalAnggaran).clamp(0.0, 1.0)
        : 0.0;

    Color barColor;
    if (ratio < 0.5) {
      barColor = Colors.green;
    } else if (ratio < 0.8) {
      barColor = Colors.orange;
    } else {
      barColor = Colors.red;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data.budget.kategori,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${formatCurrency.format(data.terpakai)} / ${formatCurrency.format(data.budget.totalAnggaran)}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Stack(
            children: [
              // Background bar (budget)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: 1.0,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(Colors.grey.shade200),
                ),
              ),
              // Actual bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(barColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetAnalysisData {
  final Budget budget;
  final double terpakai;
  final double dailyAvg;
  final DateTime? predictedEndDate;
  final double persen;

  _BudgetAnalysisData({
    required this.budget,
    required this.terpakai,
    required this.dailyAvg,
    this.predictedEndDate,
    required this.persen,
  });
}
