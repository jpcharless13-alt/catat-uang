// lib/widgets/saldo_aman_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/safe_balance_model.dart';
import '../models/account_model.dart';
import '../services/saldo_aman_service.dart';

/// Kartu besar yang menampilkan status Saldo Aman di home screen.
/// Auto-refresh via ValueListenableBuilder pada Hive box.
class SaldoAmanCard extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback onSettingsTap;

  const SaldoAmanCard({
    super.key,
    required this.onTap,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable:
          Hive.box<SaldoAmanConfig>('saldo_aman').listenable(),
      builder: (context, Box<SaldoAmanConfig> box, _) {
        return ValueListenableBuilder(
          valueListenable:
              Hive.box<Account>('accounts').listenable(),
          builder: (context, Box<Account> accountsBox, __) {
            return _buildCard(context, box, accountsBox);
          },
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    Box<SaldoAmanConfig> box,
    Box<Account> accountsBox,
  ) {
    final formatCurrency = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    // Ambil config (ambil yang pertama, atau buat default)
    SaldoAmanConfig config;
    if (box.isNotEmpty) {
      config = box.values.first;
    } else {
      config = SaldoAmanConfig.empty();
    }

    if (!config.isActive) {
      return const SizedBox.shrink();
    }

    // Hitung saldo aman
    final totalSaldo = accountsBox.values
        .where((a) => a.isActive)
        .fold(0.0, (sum, a) => sum + a.saldoSaatIni);
    final totalTagihan =
        SaldoAmanService.hitungTotalTagihan(config.tagihanWajib);
    final uangFleksibel = SaldoAmanService.hitungUangFleksibel(
        totalSaldo, totalTagihan, config.targetTabungan);
    final hariTersisa =
        SaldoAmanService.hitungHariTersisa(config.tanggalMasukUang);
    final batasHarian =
        SaldoAmanService.hitungBatasHarian(uangFleksibel, hariTersisa);
    final isDarurat =
        SaldoAmanService.isModeDarurat(batasHarian, hariTersisa);

    // Tentukan warna
    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    if (isDarurat) {
      statusColor = Colors.red.shade600;
      statusLabel = 'Kritis';
      statusIcon = Icons.warning_amber_rounded;
    } else if (batasHarian < 20000) {
      statusColor = Colors.orange.shade600;
      statusLabel = 'Hati-hati';
      statusIcon = Icons.info_outline_rounded;
    } else {
      statusColor = Colors.green.shade600;
      statusLabel = 'Aman';
      statusIcon = Icons.check_circle_outline_rounded;
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                statusColor.withValues(alpha: 0.1),
                statusColor.withValues(alpha: 0.05),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saldo Aman Hari Ini',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.settings,
                        size: 20, color: Colors.grey.shade500),
                    onPressed: onSettingsTap,
                    tooltip: 'Pengaturan Saldo Aman',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Batas harian (angka besar)
              Text(
                formatCurrency.format(batasHarian > 0 ? batasHarian : 0),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
              Text(
                'per hari',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 12),

              // Info detail
              Row(
                children: [
                  _buildInfoChip(
                    Icons.account_balance_wallet_outlined,
                    'Fleksibel',
                    formatCurrency
                        .format(uangFleksibel > 0 ? uangFleksibel : 0),
                  ),
                  const SizedBox(width: 16),
                  _buildInfoChip(
                    Icons.calendar_today_outlined,
                    'Sisa hari',
                    '$hariTersisa hari',
                  ),
                ],
              ),

              // Mode darurat
              if (isDarurat) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.emergency,
                          color: Colors.red.shade600, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mode Darurat Aktif — Tap untuk lihat rencana',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 8),
              // Hint tap
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app, size: 14, color: Colors.grey.shade400),
                  const SizedBox(width: 4),
                  Text(
                    'Tap untuk cek belanja',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
