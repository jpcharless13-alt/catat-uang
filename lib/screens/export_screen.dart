// lib/screens/export_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../services/export_service.dart';
import '../widgets/book_selector.dart';

/// Layar untuk export transaksi ke CSV dengan filter.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  DateTime? _fromDate;
  DateTime? _toDate;
  String? _selectedKategori;
  String? _selectedTipe;
  String? _selectedBookId;
  bool _isExporting = false;
  List<Map<String, dynamic>> _preview = [];
  bool _showPreview = false;

  final formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final dateFormat = DateFormat('d MMM yyyy');

  @override
  void initState() {
    super.initState();
    // Default: bulan ini
    final now = DateTime.now();
    _fromDate = DateTime(now.year, now.month, 1);
    _toDate = now;
    _loadPreview();
  }

  void _loadPreview() {
    final box = Hive.box<Transaction>('transactions');
    final transactions = box.values.toList();
    setState(() {
      _preview = ExportService.previewTransactions(
        transactions,
        from: _fromDate,
        to: _toDate,
        kategori: _selectedKategori,
        tipe: _selectedTipe,
      );
      _showPreview = true;
    });
  }

  Future<void> _selectFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() => _fromDate = picked);
      _loadPreview();
    }
  }

  Future<void> _selectToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() => _toDate = picked);
      _loadPreview();
    }
  }

  Future<void> _export() async {
    setState(() => _isExporting = true);
    try {
      final file = await ExportService.exportLocalTransactionsToCsv(
        Hive.box<Transaction>('transactions').values.toList(),
        from: _fromDate,
        to: _toDate,
        kategori: _selectedKategori,
        tipe: _selectedTipe,
      );

      setState(() => _isExporting = false);

      if (mounted) {
        // Tampilkan dialog sukses + share
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
            title: const Text('Export Berhasil!'),
            content: Text('${_preview.length} transaksi berhasil di-export ke CSV.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Share'),
                onPressed: () {
                  Navigator.pop(ctx);
                  ExportService.shareCsvFile(file);
                },
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() => _isExporting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal export: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get unique categories
    final categories = Hive.box<Transaction>('transactions')
        .values
        .map((t) => t.kategori)
        .toSet()
        .toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Export CSV'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Section
            const Text('Filter Export',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Date Range
            Row(
              children: [
                Expanded(
                  child: _buildDateTile(
                    'Dari Tanggal',
                    _fromDate,
                    _selectFromDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDateTile(
                    'Sampai Tanggal',
                    _toDate,
                    _selectToDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Kategori filter
            DropdownButtonFormField<String>(
              value: _selectedKategori,
              decoration: const InputDecoration(
                labelText: 'Kategori (opsional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: [
                const DropdownMenuItem(
                    value: null, child: Text('Semua Kategori')),
                ...categories.map((cat) =>
                    DropdownMenuItem(value: cat, child: Text(cat))),
              ],
              onChanged: (v) {
                setState(() => _selectedKategori = v);
                _loadPreview();
              },
            ),
            const SizedBox(height: 12),

            // Tipe filter
            DropdownButtonFormField<String>(
              value: _selectedTipe,
              decoration: const InputDecoration(
                labelText: 'Tipe Transaksi (opsional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.swap_vert),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua Tipe')),
                const DropdownMenuItem(
                    value: 'pemasukan', child: Text('Pemasukan')),
                const DropdownMenuItem(
                    value: 'pengeluaran', child: Text('Pengeluaran')),
              ],
              onChanged: (v) {
                setState(() => _selectedTipe = v);
                _loadPreview();
              },
            ),
            const SizedBox(height: 12),

            // Book filter
            BookSelector(
              selectedBookId: _selectedBookId,
              onChanged: (v) {
                setState(() => _selectedBookId = v);
                _loadPreview();
              },
            ),
            const SizedBox(height: 20),

            // Preview
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Preview: ${_preview.length} transaksi',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Total: ${formatCurrency.format(_preview.fold(0.0, (sum, t) => sum + (t['nominal'] as double)))}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Preview list (max 10 items)
            if (_preview.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Tidak ada transaksi dengan filter ini.',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ),
                ),
              )
            else
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _preview.length > 10 ? 10 : _preview.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final t = _preview[index];
                    final isIncome = t['type'] == 'pemasukan';
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            isIncome ? Colors.green.shade50 : Colors.red.shade50,
                        child: Icon(
                          isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 16,
                          color: isIncome ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        t['deskripsi'] ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(
                        '${t['kategori']} • ${DateFormat('d/M').format(t['tanggal'])}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      trailing: Text(
                        '${isIncome ? '+' : '-'}${formatCurrency.format(t['nominal'])}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isIncome ? Colors.green : Colors.red,
                        ),
                      ),
                    );
                  },
                ),
              ),
            if (_preview.length > 10)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '... dan ${_preview.length - 10} transaksi lainnya',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 24),

            // Export Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: _isExporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.download),
                label: Text(_isExporting
                    ? 'Mengexport...'
                    : 'Export ${_preview.length} Transaksi ke CSV'),
                onPressed: _isExporting || _preview.isEmpty ? null : _export,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTile(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          date != null ? dateFormat.format(date) : 'Pilih tanggal',
          style: TextStyle(
            color: date != null ? null : Colors.grey,
          ),
        ),
      ),
    );
  }
}
