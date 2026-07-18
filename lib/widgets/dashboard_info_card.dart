// lib/widgets/dashboard_info_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget kartu informasi untuk menampilkan ringkasan data di dashboard.
/// Mendukung tampilan dua baris nominal (misal: saldo dompet dan total uang).
class DashboardInfoCard extends StatelessWidget {
  final String title;
  final double amount;
  final double? amount2; // Nominal baris kedua (opsional)
  final String? title2; // Judul nominal baris kedua (opsional)
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final VoidCallback? onAdd; // Aksi saat tombol tambah diklik (opsional)

  const DashboardInfoCard({
    super.key,
    required this.title,
    required this.amount,
    this.amount2,
    this.title2,
    required this.icon,
    required this.iconColor,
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
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      formatCurrency.format(amount), // Nominal utama
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Tampilkan baris kedua jika amount2 dan title2 disediakan
                    if (amount2 != null && title2 != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          '$title2: ${formatCurrency.format(amount2)}', // Nominal kedua
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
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
                      color: iconColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.add, color: iconColor, size: 20),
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
