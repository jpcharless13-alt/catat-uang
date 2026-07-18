// lib/widgets/budget_card.dart

import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/widgets/donut_progress.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Card widget untuk menampilkan ringkasan budget.
/// Termasuk donut progress, warna dinamis, dan info carry over.
class BudgetCard extends StatelessWidget {
  final Budget budget;
  final double totalTerpakai;
  final double? carryOverAmount;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const BudgetCard({
    super.key,
    required this.budget,
    required this.totalTerpakai,
    this.carryOverAmount,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final effectiveBudget = budget.totalAnggaran + (carryOverAmount ?? 0);
    final sisa = effectiveBudget - totalTerpakai;
    final persen = effectiveBudget > 0
        ? (totalTerpakai / effectiveBudget).clamp(0.0, 2.0)
        : 0.0;

    // Warna progress: hijau → kuning → merah
    Color progressColor;
    String statusText;
    IconData statusIcon;

    if (persen < 0.5) {
      progressColor = Colors.green;
      statusText = 'Aman';
      statusIcon = Icons.check_circle;
    } else if (persen < 0.8) {
      progressColor = Colors.orange;
      statusText = 'Perhatian';
      statusIcon = Icons.info;
    } else if (persen < 1.0) {
      progressColor = Colors.deepOrange;
      statusText = 'Hampir Habis!';
      statusIcon = Icons.warning;
    } else {
      progressColor = Colors.red;
      statusText = 'Melebihi Batas!';
      statusIcon = Icons.error;
    }

    // Flexibility indicator
    final flexibilityPercent = budget.flexibilityPercent ?? 10.0;
    final flexibilityAmount = budget.totalAnggaran * flexibilityPercent / 100;
    final isOverFlexibility = totalTerpakai > budget.totalAnggaran + flexibilityAmount;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Donut Progress di kiri
              DonutProgress(
                percentage: (persen * 100).clamp(0, 100),
                size: 72,
                bottomText: statusText,
                color: progressColor,
              ),
              const SizedBox(width: 16),

              // Info di kanan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: nama budget + actions
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                budget.kategori,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _periodLabel(budget.periode),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(statusIcon, color: progressColor, size: 20),
                        if (onDelete != null) ...[
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red, size: 20),
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            tooltip: 'Hapus Anggaran',
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Info nominal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatCurrency.format(totalTerpakai),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: progressColor,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'dari ${formatCurrency.format(budget.totalAnggaran)}',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Sisa
                    Text(
                      'Sisa ${formatCurrency.format(sisa < 0 ? 0 : sisa)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: sisa < 0 ? Colors.red : Colors.black87,
                        fontSize: 13,
                      ),
                    ),

                    // Carry over info
                    if (carryOverAmount != null && carryOverAmount! > 0) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_forward,
                                size: 14, color: Colors.blue.shade700),
                            const SizedBox(width: 4),
                            Text(
                              '${formatCurrency.format(carryOverAmount)} dari bulan lalu',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Warning kalau hampir habis
                    if (persen >= 0.8 && persen < 1.0) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber,
                                size: 14, color: Colors.orange.shade800),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Hati-hati, sudah ${(persen * 100).toStringAsFixed(0)}% terpakai!',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.orange.shade800,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Over budget warning
                    if (persen >= 1.0) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline,
                                size: 14, color: Colors.red.shade800),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                isOverFlexibility
                                    ? 'Budget terlampaui! Melebihi batas fleksibilitas ${flexibilityPercent.toStringAsFixed(0)}%.'
                                    : 'Budget terlampaui! Masih dalam toleransi fleksibilitas ${flexibilityPercent.toStringAsFixed(0)}%.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.red.shade800,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _periodLabel(String periode) {
    switch (periode.toLowerCase()) {
      case 'weekly':
      case 'mingguan':
        return 'Mingguan';
      case 'yearly':
      case 'tahunan':
        return 'Tahunan';
      case 'custom':
        return 'Custom';
      default:
        return 'Bulanan';
    }
  }
}
