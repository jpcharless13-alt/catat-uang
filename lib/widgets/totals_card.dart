import 'package:catat_uang/models/transaction_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TotalsCard extends StatelessWidget {
  final List<Transaction> transaksi;
  final VoidCallback onUtangTapped;
  final VoidCallback onPiutangTapped;

  const TotalsCard({
    super.key,
    required this.transaksi,
    required this.onUtangTapped,
    required this.onPiutangTapped,
  });

  @override
  Widget build(BuildContext context) {
    double totalPemasukan = transaksi
        .where((t) => t.type == 'pemasukan')
        .fold(0.0, (sum, item) => sum + item.nominal);
    double totalPengeluaran = transaksi
        .where((t) => t.type == 'pengeluaran')
        .fold(0.0, (sum, item) => sum + item.nominal);
    final piutangKategori = transaksi
        .where((t) => t.type == 'piutang')
        .map((t) => t.kategori)
        .toSet();
    final utangKategori = transaksi
        .where((t) => t.type == 'utang')
        .map((t) => t.kategori)
        .toSet();

    double sisaPiutang = 0;
    for (var kategori in piutangKategori) {
      final totalPinjaman = transaksi
          .where((t) => t.type == 'piutang' && t.kategori == kategori)
          .fold(0.0, (s, i) => s + i.nominal);
      final totalPenerimaan = transaksi
          .where((t) => t.type == 'pemasukan' && t.kategori == kategori)
          .fold(0.0, (s, i) => s + i.nominal);
      sisaPiutang += totalPinjaman - totalPenerimaan;
    }

    double sisaUtang = 0;
    for (var kategori in utangKategori) {
      final totalPinjaman = transaksi
          .where((t) => t.type == 'utang' && t.kategori == kategori)
          .fold(0.0, (s, i) => s + i.nominal);
      final totalPembayaran = transaksi
          .where((t) => t.type == 'pengeluaran' && t.kategori == kategori)
          .fold(0.0, (s, i) => s + i.nominal);
      sisaUtang += totalPinjaman - totalPembayaran;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTotalItem(
                    'Pemasukan', totalPemasukan, Colors.green, context, null),
                _buildTotalItem(
                    'Pengeluaran', totalPengeluaran, Colors.red, context, null),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTotalItem('Sisa Utang Saya', sisaUtang, Colors.orange,
                    context, onUtangTapped),
                _buildTotalItem('Sisa Piutang Saya', sisaPiutang, Colors.blue,
                    context, onPiutangTapped),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalItem(String title, double amount, Color color,
      BuildContext context, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 16, color: color)),
            const SizedBox(height: 4),
            Text(
              NumberFormat.currency(
                      locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                  .format(amount),
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
