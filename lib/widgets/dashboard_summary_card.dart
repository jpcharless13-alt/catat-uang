// lib/widgets/dashboard_summary_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget kartu ringkasan untuk menampilkan satu nominal besar di dashboard
/// (misal: Pemasukan Bulan Ini, Pengeluaran Bulan Ini).
class DashboardSummaryCard extends StatelessWidget {
  final String title; // Judul kartu
  final double amount; // Nominal utama
  final Color color; // Warna nominal dan ikon
  final IconData icon; // Ikon kartu
  final VoidCallback onAdd; // Aksi saat tombol tambah diklik
  final VoidCallback onTap; // Aksi saat kartu diklik

  const DashboardSummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
    required this.onAdd,
    required this.onTap, // onTap sekarang wajib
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: color, size: 20), // Ikon kartu
                      const SizedBox(width: 8),
                      Text(
                        title, // Judul kartu
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  // Tombol tambah
                  InkWell(
                    onTap: onAdd,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.add, color: color, size: 22),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                formatCurrency.format(amount), // Nominal utama
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
