// lib/widgets/budget_alert.dart

import 'package:catat_uang/models/budget_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Alert widget yang muncul di halaman utama kalau ada budget yang over.
/// Persona-driven: Gen Z, Ayah, Ibu.
class BudgetAlert extends StatelessWidget {
  final List<BudgetOverInfo> overBudgets;
  final String persona; // 'gen_z', 'ayah', 'ibu', default
  final VoidCallback? onTap;

  const BudgetAlert({
    super.key,
    required this.overBudgets,
    this.persona = 'default',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (overBudgets.isEmpty) return const SizedBox.shrink();

    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final firstOver = overBudgets.first;
    final message = _getPersonaMessage(firstOver.kategori, persona);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        elevation: 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red.shade700,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade900,
                        ),
                      ),
                      if (overBudgets.length > 1) ...[
                        const SizedBox(height: 4),
                        Text(
                          '+${overBudgets.length - 1} budget lainnya juga over',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        '${firstOver.kategori}: ${formatCurrency.format(firstOver.terpakai)} dari ${formatCurrency.format(firstOver.anggaran)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.red.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getPersonaMessage(String kategori, String persona) {
    switch (persona) {
      case 'gen_z':
        return 'Woah, budget $kategori sudah over! Santai dulu, kawan ☕';
      case 'ayah':
        return 'Anggaran $kategori melebihi batas. Evaluasi pengeluaran non-esensial.';
      case 'ibu':
        return 'Bunda, anggaran $kategori sudah lebih dari yang direncanakan. Yuk, cek lagi.';
      default:
        return 'Budget $kategori sudah melebihi batas anggaran!';
    }
  }
}

/// Info budget yang over.
class BudgetOverInfo {
  final String id;
  final String kategori;
  final double anggaran;
  final double terpakai;
  final double persen;

  BudgetOverInfo({
    required this.id,
    required this.kategori,
    required this.anggaran,
    required this.terpakai,
    required this.persen,
  });
}
