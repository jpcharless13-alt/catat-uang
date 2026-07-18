// lib/widgets/combined_summary_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget kartu ringkasan yang menampilkan dua nominal dengan warna berbeda
/// dalam satu baris (misal: Pemasukan / Pengeluaran).
class CombinedSummaryCard extends StatelessWidget {
  final String title; // Judul kartu
  final IconData icon; // Ikon kartu
  final Color iconColor; // Warna ikon

  final double amount1; // Nominal pertama
  final Color color1; // Warna nominal pertama

  final double amount2; // Nominal kedua
  final Color color2; // Warna nominal kedua

  final VoidCallback onTap; // Aksi saat kartu diklik
  final VoidCallback? onAdd; // Aksi saat tombol tambah diklik (opsional)

  const CombinedSummaryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.amount1,
    required this.color1,
    required this.amount2,
    required this.color2,
    required this.onTap,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias, // Memastikan efek InkWell terlihat rapi
      child: InkWell(
        onTap: onTap, // Aksi saat kartu diklik
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 24), // Ikon kartu
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title, // Judul kartu
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Text(
                          formatCurrency.format(amount1), // Nominal pertama
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: color1,
                          ),
                        ),
                        Text(
                          " / ", // Pemisah antar nominal
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        Text(
                          formatCurrency.format(amount2), // Nominal kedua
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: color2,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              // Tombol tambah atau ikon panah, tergantung ada/tidaknya onAdd
              if (onAdd != null)
                InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child:
                        Icon(Icons.add, color: Colors.grey.shade700, size: 20),
                  ),
                )
              else
                Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.grey.shade600),
            ],
          ),
        ),
      ),
    );
  }
}
