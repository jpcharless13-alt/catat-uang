// lib/screens/debt_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Import Hive
import '../models/transaction_model.dart';
import '../models/debt_loan_model.dart'; // Import DebtLoan model
import '../services/api_service.dart';
import 'transaction_screen.dart';

/// Layar untuk menampilkan detail spesifik dari satu entitas utang atau piutang.
class DebtDetailScreen extends StatefulWidget {
  final String debtLoanId; // ID dari DebtLoan yang akan ditampilkan detailnya
  final List<Transaction> allTransactions; // Semua transaksi untuk konteks

  const DebtDetailScreen({
    super.key,
    required this.debtLoanId,
    required this.allTransactions,
  });

  @override
  State<DebtDetailScreen> createState() => _DebtDetailScreenState();
}

class _DebtDetailScreenState extends State<DebtDetailScreen> {
  late Box<DebtLoan> _debtLoanBox;
  late DebtLoan _currentDebtLoan;
  late List<Transaction>
      _localTransactions; // Transaksi yang terkait DebtLoan ini

  @override
  void initState() {
    super.initState();
    _debtLoanBox = Hive.box<DebtLoan>('debt_loans');
    _loadDebtLoanDetails();
  }

  /// Memuat detail DebtLoan dan transaksi terkait.
  void _loadDebtLoanDetails() {
    _currentDebtLoan = _debtLoanBox.get(widget.debtLoanId)!;
    _localTransactions = widget.allTransactions
        .where((t) => t.debtLoanId == widget.debtLoanId)
        .toList();
    _localTransactions.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    setState(() {}); // Perbarui UI setelah data dimuat
  }

  /// Mencatat pembayaran baru untuk DebtLoan ini.
  void _recordNewPayment() async {
    final paymentType =
        _currentDebtLoan.tipe == 'utang' ? 'pengeluaran' : 'pemasukan';
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TransactionScreen(
          transaction: Transaction.empty().copyWith(
            kategori: _currentDebtLoan
                .namaPihak, // Kategori transaksi pembayaran adalah nama pihak
            type: paymentType,
            debtLoanId: _currentDebtLoan.id, // Link ke DebtLoan ini
          ),
          initialType: paymentType,
        ),
      ),
    );

    if (result != null && result is Transaction) {
      // Transaksi pembayaran akan ditambahkan ke Hive di CatatScreen
      // Kita hanya perlu memuat ulang data di sini
      _loadDebtLoanDetails();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pembayaran berhasil dicatat.'),
            backgroundColor: Colors.green),
      );
    }
  }

  /// Menghapus transaksi terkait dari DebtLoan ini.
  void _deleteTransaction(String transactionId) async {
    final transactionBox = Hive.box<Transaction>('transactions');
    final transactionToDelete =
        _localTransactions.firstWhere((t) => t.id == transactionId);

    // Batalkan efek transaksi pada DebtLoan master
    final updatedDebtLoan = _currentDebtLoan.copyWith(
      jumlahTerbayar:
          _currentDebtLoan.jumlahTerbayar - transactionToDelete.nominal,
    );
    await _debtLoanBox.put(_currentDebtLoan.id, updatedDebtLoan);
    await ApiService.updateDebtLoan(_currentDebtLoan.id, {
      'jumlahTerbayar': updatedDebtLoan.jumlahTerbayar,
    });

    // Hapus transaksi dari Hive
    final key = await _findHiveKeyForTransaction(transactionId);
    if (key != null) {
      await transactionBox.delete(key);
    }
    await ApiService.deleteTransaction(transactionId);

    _loadDebtLoanDetails(); // Muat ulang data
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Transaksi berhasil dihapus.'),
          backgroundColor: Colors.red),
    );
  }

  // Fungsi untuk mencari key di Hive berdasarkan ID transaksi
  Future<dynamic> _findHiveKeyForTransaction(String transactionId) async {
    final box = Hive.box<Transaction>('transactions');
    final Map<dynamic, Transaction> map = box.toMap();
    return map.keys
        .firstWhere((key) => map[key]!.id == transactionId, orElse: () => null);
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final bool isLunas =
        (_currentDebtLoan.jumlahPokok - _currentDebtLoan.jumlahTerbayar) <= 0;

    return Scaffold(
      appBar: AppBar(title: Text('Detail: ${_currentDebtLoan.namaPihak}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildSummaryCard(formatCurrency, _currentDebtLoan, isLunas),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Linimasa Transaksi',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${_localTransactions.length} kejadian'),
              ],
            ),
          ),
          const Divider(indent: 16, endIndent: 16),
          Expanded(
            child: _localTransactions.isEmpty
                ? const Center(
                    child: Text('Belum ada riwayat transaksi terkait.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    itemCount: _localTransactions.length,
                    itemBuilder: (context, index) {
                      return _buildTimelineTile(
                          _localTransactions[index], formatCurrency);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _recordNewPayment,
        icon: const Icon(Icons.add),
        label: const Text('Catat Pembayaran'),
      ),
    );
  }

  /// Membangun kartu ringkasan untuk DebtLoan.
  Widget _buildSummaryCard(
      NumberFormat formatCurrency, DebtLoan debtLoan, bool isLunas) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Chip(
                label: Text(isLunas ? 'LUNAS' : 'BELUM LUNAS',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                backgroundColor:
                    isLunas ? Colors.green.shade100 : Colors.orange.shade100,
                labelStyle: TextStyle(
                    color: isLunas
                        ? Colors.green.shade800
                        : Colors.orange.shade800),
              ),
            ),
            _buildSummaryRow(
                'Total Pinjaman:', formatCurrency.format(debtLoan.jumlahPokok)),
            _buildSummaryRow('Total Terbayar:',
                formatCurrency.format(debtLoan.jumlahTerbayar),
                color: Colors.green),
            if (debtLoan.cicilanBulanan != null && debtLoan.cicilanBulanan! > 0)
              _buildSummaryRow('Cicilan Bulanan:',
                  formatCurrency.format(debtLoan.cicilanBulanan!)),
            if (debtLoan.tenorBulan != null && debtLoan.tenorBulan! > 0)
              _buildSummaryRow('Tenor:', '${debtLoan.tenorBulan} bulan'),
            if (debtLoan.tanggalJatuhTempo != null)
              _buildSummaryRow(
                  'Jatuh Tempo:',
                  DateFormat('d MMMM yyyy', 'id_ID')
                      .format(debtLoan.tanggalJatuhTempo!)),
            const Divider(height: 20),
            _buildSummaryRow(
                'Sisa Pokok:',
                formatCurrency
                    .format(debtLoan.jumlahPokok - debtLoan.jumlahTerbayar),
                isBold: true,
                color: isLunas
                    ? Colors.green
                    : (debtLoan.tipe == 'utang' ? Colors.orange : Colors.blue)),
          ],
        ),
      ),
    );
  }

  /// Helper untuk membangun baris ringkasan.
  Widget _buildSummaryRow(String label, String value,
      {Color? color, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: color)),
        ],
      ),
    );
  }

  /// Membangun tile untuk setiap event di linimasa transaksi.
  Widget _buildTimelineTile(Transaction event, NumberFormat formatCurrency) {
    final formattedDate =
        DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(event.timestamp);
    IconData icon;
    Color color;
    String title = event.deskripsi;
    String prefix;

    // Tentukan ikon dan warna berdasarkan tipe transaksi
    if (event.type == 'utang' || event.type == 'piutang') {
      // Transaksi awal utang/piutang
      icon = Icons.add_circle_outline;
      color = event.type == 'utang' ? Colors.orange : Colors.blue;
      if (title.isEmpty) title = "Pinjaman Baru";
      prefix = '+';
    } else {
      // Transaksi pembayaran/penerimaan
      icon = Icons
          .remove_circle_outline; // Menggunakan remove_circle_outline untuk pembayaran
      color = Colors.green; // Warna hijau untuk pembayaran/penerimaan
      if (title.isEmpty) title = "Pembayaran";
      prefix = '-';
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        leading: Icon(icon, color: color, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(formattedDate),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$prefix ${formatCurrency.format(event.nominal)}',
                style: TextStyle(
                    color: color, fontSize: 16, fontWeight: FontWeight.w500)),
            IconButton(
              icon:
                  const Icon(Icons.delete_outline, color: Colors.red, size: 20),
              onPressed: () => _deleteTransaction(event.id),
              tooltip: 'Hapus Transaksi',
            ),
          ],
        ),
      ),
    );
  }
}
