// lib/screens/report_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pie_chart/pie_chart.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart'; // Import Category model
import 'category_mapping_screen.dart';

/// Layar untuk menampilkan laporan alokasi pengeluaran bulanan.
class ReportScreen extends StatefulWidget {
  final List<Transaction> transactions; // Semua transaksi
  final Map<String, String> categoryMapping; // Peta kategori untuk alokasi
  final String activePersona; // Persona aktif (untuk grup kategori)
  final List<String>
      allExpenseCategories; // Semua kategori pengeluaran yang ada
  final List<Category> categories; // Daftar kategori dinamis

  const ReportScreen({
    super.key,
    required this.transactions,
    required this.categoryMapping,
    required this.activePersona,
    required this.allExpenseCategories,
    required this.categories, // Categories sekarang wajib
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late Map<String, String> _localMapping;

  @override
  void initState() {
    super.initState();
    _localMapping = Map<String, String>.from(widget.categoryMapping);
  }

  /// Navigasi ke layar CategoryMappingScreen untuk mengubah peta kategori.
  void _navigateToMappingScreen() async {
    final updatedMapping =
        await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (context) => CategoryMappingScreen(
          allExpenseCategories: widget.allExpenseCategories,
          currentMapping: _localMapping,
          activePersona: widget.activePersona,
          categories: widget.categories, // Teruskan daftar kategori
        ),
      ),
    );

    if (updatedMapping != null) {
      setState(() {
        _localMapping = updatedMapping;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    // Filter transaksi pengeluaran bulan ini
    final monthlyExpenses = widget.transactions
        .where((t) =>
            t.type == 'pengeluaran' &&
            t.timestamp.isAfter(startOfMonth) &&
            t.timestamp.isBefore(endOfMonth))
        .toList();

    // Hitung alokasi berdasarkan peta kategori
    final Map<String, double> allocationData = {};
    for (var trx in monthlyExpenses) {
      final group = _localMapping[trx.kategori] ?? 'Belum Dikategorikan';
      allocationData[group] = (allocationData[group] ?? 0) + trx.nominal;
    }

    final double totalExpenses =
        allocationData.values.fold(0.0, (sum, item) => sum + item);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.of(context)
            .pop(_localMapping); // Kirim data terbaru saat kembali
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
              'Laporan Alokasi - ${DateFormat('MMMM yyyy', 'id_ID').format(now)}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.map),
              tooltip: 'Ubah Peta Kategori',
              onPressed: _navigateToMappingScreen,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Pengeluaran Bulan Ini: ${formatCurrency.format(totalExpenses)}',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              if (allocationData.isNotEmpty)
                PieChart(
                  dataMap: allocationData,
                  animationDuration: const Duration(milliseconds: 800),
                  chartLegendSpacing: 32,
                  chartRadius: MediaQuery.of(context).size.width / 2.5,
                  legendOptions: const LegendOptions(
                    showLegendsInRow: false,
                    legendPosition: LegendPosition.right,
                    showLegends: true,
                    legendTextStyle: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  chartValuesOptions: const ChartValuesOptions(
                    showChartValueBackground: true,
                    showChartValues: true,
                    showChartValuesInPercentage: true,
                    showChartValuesOutside: false,
                    decimalPlaces: 0,
                  ),
                )
              else
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Text(
                      'Belum ada data pengeluaran bulan ini.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ),
              const Divider(height: 40),
              Text(
                'Rincian Alokasi',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (allocationData.isNotEmpty)
                ...allocationData.entries.map((entry) {
                  final percentage = totalExpenses > 0
                      ? (entry.value / totalExpenses * 100)
                      : 0;
                  return Card(
                    child: ListTile(
                      title: Text(entry.key),
                      trailing: Text(formatCurrency.format(entry.value),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${percentage.toStringAsFixed(1)}% dari total pengeluaran'),
                    ),
                  );
                })
              else
                const Text('Tidak ada rincian.'),
            ],
          ),
        ),
      ),
    );
  }
}
