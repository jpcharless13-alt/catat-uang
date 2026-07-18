// lib/widgets/debt_summary_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget kartu ringkasan untuk menampilkan total utang dan piutang.
class DebtSummaryCard extends StatelessWidget {
  final double totalUtang; // Total sisa utang Anda
  final double totalPiutang; // Total sisa piutang Anda
  final VoidCallback onTap; // Aksi saat kartu diklik

  const DebtSummaryCard({
    super.key,
    required this.totalUtang,
    required this.totalPiutang,
    required this.onTap,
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
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.swap_horiz,
                  color: Colors.purple, size: 28), // Ikon utang/piutang
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Utang & Piutang", // Judul kartu
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Tampilkan ringkasan utang dan piutang dalam satu baris
                    Row(
                      children: [
                        Text(
                          formatCurrency
                              .format(totalUtang), // Nominal total utang
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange), // Warna untuk utang
                        ),
                        Text(
                          " / ", // Pemisah
                          style: TextStyle(
                              fontSize: 16, color: Colors.grey.shade500),
                        ),
                        Text(
                          formatCurrency
                              .format(totalPiutang), // Nominal total piutang
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue), // Warna untuk piutang
                        ),
                      ],
                    )
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.grey.shade600), // Ikon panah
            ],
          ),
        ),
      ),
    );
  }
}
