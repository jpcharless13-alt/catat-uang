// lib/screens/periodic_bill_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/safe_balance_model.dart';
import 'add_edit_tagihan_screen.dart';

/// Detail tagihan periodik dengan informasi cycle, next date, status.
class PeriodicBillDetailScreen extends StatefulWidget {
  final Tagihan tagihan;
  final ValueChanged<Tagihan> onUpdate;

  const PeriodicBillDetailScreen({
    super.key,
    required this.tagihan,
    required this.onUpdate,
  });

  @override
  State<PeriodicBillDetailScreen> createState() => _PeriodicBillDetailScreenState();
}

class _PeriodicBillDetailScreenState extends State<PeriodicBillDetailScreen> {
  late Tagihan _tagihan;

  @override
  void initState() {
    super.initState();
    _tagihan = widget.tagihan;
  }

  String _getCycleLabel(String? cycleType) {
    switch (cycleType) {
      case 'daily':
        return 'Harian';
      case 'weekly':
        return 'Mingguan';
      case 'monthly':
        return 'Bulanan';
      case 'yearly':
        return 'Tahunan';
      case 'custom':
        return 'Custom';
      default:
        return 'Bulanan';
    }
  }

  String _getStatusLabel(bool sudahDibayar) {
    return sudahDibayar ? 'Sudah Dibayar' : 'Belum Dibayar';
  }

  Color _getStatusColor(bool sudahDibayar) {
    return sudahDibayar ? Colors.green : Colors.orange;
  }

  void _togglePaid() {
    setState(() {
      _tagihan = _tagihan.copyWith(sudahDibayar: !_tagihan.sudahDibayar);
    });
    widget.onUpdate(_tagihan);
  }

  void _editTagihan() async {
    final result = await Navigator.of(context).push<Tagihan>(
      MaterialPageRoute(
        builder: (context) => AddEditTagihanScreen(tagihan: _tagihan),
      ),
    );
    if (result != null) {
      setState(() => _tagihan = result);
      widget.onUpdate(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final now = DateTime.now();
    final daysUntilDue = _tagihan.tanggalJatuhTempo != null
        ? _tagihan.tanggalJatuhTempo!.difference(now).inDays
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tagihan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editTagihan,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      _tagihan.sudahDibayar
                          ? Icons.check_circle
                          : Icons.receipt_long,
                      size: 48,
                      color: _getStatusColor(_tagihan.sudahDibayar),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _tagihan.nama,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatCurrency.format(_tagihan.nominal),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(_tagihan.sudahDibayar)
                            .withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusLabel(_tagihan.sudahDibayar),
                        style: TextStyle(
                          color: _getStatusColor(_tagihan.sudahDibayar),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Info Cards
            _buildInfoRow(Icons.calendar_today, 'Jatuh Tempo',
                _tagihan.tanggalJatuhTempo != null
                    ? DateFormat('d MMMM yyyy').format(_tagihan.tanggalJatuhTempo!)
                    : 'Tidak ditentukan'),
            _buildInfoRow(Icons.repeat, 'Frekuensi',
                _getCycleLabel('monthly')), // Default monthly for existing tagihan
            if (daysUntilDue != null)
              _buildInfoRow(
                Icons.timer,
                'Sisa Waktu',
                daysUntilDue > 0
                    ? '$daysUntilDue hari lagi'
                    : daysUntilDue == 0
                        ? 'Hari ini!'
                        : 'Terlambat ${-daysUntilDue} hari',
                valueColor: daysUntilDue <= 0 ? Colors.red : Colors.green,
              ),

            const SizedBox(height: 24),

            // Action Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: Icon(_tagihan.sudahDibayar
                    ? Icons.undo
                    : Icons.check),
                label: Text(_tagihan.sudahDibayar
                    ? 'Batalkan Pembayaran'
                    : 'Tandai Sudah Dibayar'),
                onPressed: _togglePaid,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _tagihan.sudahDibayar
                      ? Colors.orange
                      : Colors.green,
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

  Widget _buildInfoRow(IconData icon, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                Text(value,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: valueColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
