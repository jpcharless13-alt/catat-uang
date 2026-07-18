// lib/screens/debt_report_screen.dart

import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/debt_loan_model.dart'; // Import DebtLoan model
import 'package:catat_uang/screens/debt_detail_screen.dart';
import 'package:catat_uang/screens/transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Import Hive

/// Layar untuk menampilkan laporan ringkasan utang dan piutang.
class DebtReportScreen extends StatefulWidget {
  final List<Transaction> transaksi; // Semua transaksi
  final List<DebtLoan> debtLoans; // Semua DebtLoan master
  final Function(List<Transaction>, List<DebtLoan>) onUpdate; // Callback update

  const DebtReportScreen({
    super.key,
    required this.transaksi,
    required this.debtLoans,
    required this.onUpdate,
  });

  @override
  State<DebtReportScreen> createState() => _DebtReportScreenState();
}

class _DebtReportScreenState extends State<DebtReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<Transaction> _localTransactions;
  late List<DebtLoan> _localDebtLoans; // Daftar DebtLoan lokal

  @override
  void initState() {
    super.initState();
    _localTransactions = List<Transaction>.from(widget.transaksi);
    _localDebtLoans = List<DebtLoan>.from(widget.debtLoans);
    _tabController = TabController(length: 2, vsync: this);
  }

  /// Navigasi ke form tambah transaksi untuk utang/piutang baru.
  void _navigateToAddForm(String type) async {
    final result = await Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => TransactionScreen(initialType: type)));
    if (result != null) {
      if (result is Transaction) {
        // Transaksi awal utang/piutang akan dibuat di CatatScreen
        // Kita hanya perlu memuat ulang data di sini
        _loadDataFromHive();
      } else if (result is DebtLoan) {
        // Jika yang kembali adalah DebtLoan baru, tambahkan ke box
        await Hive.box<DebtLoan>('debt_loans').put(result.id, result);
        _loadDataFromHive();
      }
    }
  }

  /// Memuat ulang data transaksi dan DebtLoan dari Hive.
  void _loadDataFromHive() {
    setState(() {
      _localTransactions =
          Hive.box<Transaction>('transactions').values.toList();
      _localDebtLoans = Hive.box<DebtLoan>('debt_loans').values.toList();
      _localTransactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  /// Navigasi ke layar detail DebtLoan.
  void _navigateToDetail(String debtLoanId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DebtDetailScreen(
          debtLoanId: debtLoanId,
          allTransactions:
              _localTransactions, // Teruskan semua transaksi untuk linimasa
        ),
      ),
    );
    // Setelah kembali dari detail, muat ulang data untuk memastikan update terbaru
    _loadDataFromHive();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) {
          return;
        }
        // Panggil onUpdate saat kembali untuk memberitahu parent screen
        widget.onUpdate(_localTransactions, _localDebtLoans);
        Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laporan Utang & Piutang'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Utang Saya'),
              Tab(text: 'Piutang Saya'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildDebtSection('utang'),
            _buildDebtSection('piutang'),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            final type = _tabController.index == 0 ? 'utang' : 'piutang';
            _navigateToAddForm(type);
          },
          tooltip: 'Tambah Utang/Piutang Baru',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  /// Membangun bagian utang atau piutang.
  Widget _buildDebtSection(String type) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final relevantDebtLoans =
        _localDebtLoans.where((dl) => dl.tipe == type).toList();

    double totalRemaining = relevantDebtLoans.fold(
        0.0, (sum, dl) => sum + (dl.jumlahPokok - dl.jumlahTerbayar));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
              width: double.infinity,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type == 'utang' ? 'Utang Saya' : 'Piutang Saya',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Total Sisa: ${formatCurrency.format(totalRemaining)}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey)),
                  ])),
        ),
        const Divider(height: 1),
        Expanded(
          child: relevantDebtLoans.isEmpty
              ? const Center(child: Text('Tidak ada data.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: relevantDebtLoans.length,
                  itemBuilder: (context, index) {
                    final debtLoan = relevantDebtLoans[index];
                    return _buildDebtCard(debtLoan, formatCurrency);
                  },
                ),
        ),
      ],
    );
  }

  /// Membangun kartu untuk setiap DebtLoan.
  Widget _buildDebtCard(DebtLoan debtLoan, NumberFormat formatCurrency) {
    final sisa = debtLoan.jumlahPokok - debtLoan.jumlahTerbayar;
    final isLunas = sisa <= 0;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: () => _navigateToDetail(debtLoan.id),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(debtLoan.namaPihak,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              if (debtLoan.deskripsi.isNotEmpty)
                Text(debtLoan.deskripsi,
                    style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total Pinjaman:'),
                Text(formatCurrency.format(debtLoan.jumlahPokok),
                    style: const TextStyle(fontWeight: FontWeight.bold))
              ]),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Sudah Dibayar:'),
                Text(formatCurrency.format(debtLoan.jumlahTerbayar),
                    style: const TextStyle(color: Colors.green))
              ]),
              const Divider(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Sisa:'),
                Text(formatCurrency.format(sisa),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: debtLoan.tipe == 'utang'
                            ? Colors.orange
                            : Colors.blue)),
              ]),
              if (isLunas)
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('LUNAS',
                      style: TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
