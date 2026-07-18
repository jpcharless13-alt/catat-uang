// lib/screens/cek_belanja_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/safe_balance_model.dart';
import '../models/account_model.dart';
import '../services/saldo_aman_service.dart';

/// Screen untuk cek apakah belanja tertentu aman bagi saldo user.
class CekBelanjaScreen extends StatefulWidget {
  const CekBelanjaScreen({super.key});

  @override
  State<CekBelanjaScreen> createState() => _CekBelanjaScreenState();
}

class _CekBelanjaScreenState extends State<CekBelanjaScreen> {
  final TextEditingController _hargaController = TextEditingController();
  SaldoAmanStatus? _hasilCek;
  bool _sudahDicek = false;

  @override
  void dispose() {
    _hargaController.dispose();
    super.dispose();
  }

  void _cekBelanja() {
    final text = _hargaController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final harga = double.tryParse(text) ?? 0;

    if (harga <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan harga barang yang valid.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final saldoAmanBox = Hive.box<SaldoAmanConfig>('saldo_aman');
    final accountsBox = Hive.box<Account>('accounts');

    SaldoAmanConfig config;
    if (saldoAmanBox.isNotEmpty) {
      config = saldoAmanBox.values.first;
    } else {
      config = SaldoAmanConfig.empty();
    }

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

    final hasil = SaldoAmanService.cekStatusBelanja(
        harga, uangFleksibel, hariTersisa, batasHarian);

    setState(() {
      _hasilCek = hasil;
      _sudahDicek = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Sebelum Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.shopping_cart_checkout,
                      color: Colors.blue.shade700, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cek Sebelum Checkout',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Masukkan harga barang untuk cek apakah aman dibeli.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Input harga
            TextField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _RupiahInputFormatter(),
              ],
              decoration: InputDecoration(
                labelText: 'Harga Barang',
                prefixText: 'Rp ',
                prefixStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
                hintText: 'contoh: 50.000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),

            // Tombol cek
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _cekBelanja,
                icon: const Icon(Icons.search, size: 22),
                label: const Text(
                  'Cek Status',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Hasil cek
            if (_sudahDicek && _hasilCek != null) ...[
              _buildHasilCard(_hasilCek!, formatCurrency),
              const SizedBox(height: 16),
              _buildSaranCard(_hasilCek!, formatCurrency),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHasilCard(SaldoAmanStatus status, NumberFormat formatCurrency) {
    Color cardColor;
    Color textColor;
    IconData icon;
    String emoji;

    switch (status.level) {
      case StatusLevel.aman:
        cardColor = Colors.green.shade50;
        textColor = Colors.green.shade800;
        icon = Icons.check_circle;
        emoji = '🟢';
        break;
      case StatusLevel.pikirUlang:
        cardColor = Colors.orange.shade50;
        textColor = Colors.orange.shade800;
        icon = Icons.warning_amber_rounded;
        emoji = '🟡';
        break;
      case StatusLevel.janganDulu:
        cardColor = Colors.red.shade50;
        textColor = Colors.red.shade800;
        icon = Icons.cancel;
        emoji = '🔴';
        break;
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: textColor, size: 48),
            const SizedBox(height: 12),
            Text(
              '$emoji ${status.message}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              status.detail,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: textColor.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Setara ${status.hariYangDipakai} hari jatah harian',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaranCard(SaldoAmanStatus status, NumberFormat formatCurrency) {
    if (status.level == StatusLevel.aman) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline,
                    color: Colors.amber.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Saran',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (status.level == StatusLevel.janganDulu)
              Text(
                'Kalau tetap mau beli, kurangi pengeluaran lain ${formatCurrency.format(-status.sisaSetelahBeli)}.',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              )
            else
              Text(
                'Pertimbangkan apakah barang ini benar-benar dibutuhkan sekarang. '
                'Kalau bisa ditunda, uangmu bisa dipakai untuk hal lebih penting.',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              ),
          ],
        ),
      ),
    );
  }
}

/// Input formatter untuk format Rupiah (titik sebagai separator ribuan).
class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();

    final number = int.parse(digits);
    final formatted = NumberFormat('#,##0', 'id_ID').format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
