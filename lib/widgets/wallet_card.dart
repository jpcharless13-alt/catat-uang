// lib/widgets/wallet_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget kartu saldo dompet yang menampilkan saldo utama pengguna.
class WalletCard extends StatelessWidget {
  final double saldo; // Saldo yang akan ditampilkan
  final VoidCallback onTap; // Aksi saat kartu diklik

  const WalletCard({
    super.key,
    required this.saldo,
    required this.onTap, // onTap sekarang wajib
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Card(
      elevation: 4,
      color: Colors.blue.shade700, // Warna latar belakang kartu
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias, // Memastikan efek ripple InkWell terlihat
      child: InkWell(
        onTap: onTap, // Aksi saat kartu diklik
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Saldo Dompetku", // Judul saldo
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatCurrency.format(saldo), // Nominal saldo
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
