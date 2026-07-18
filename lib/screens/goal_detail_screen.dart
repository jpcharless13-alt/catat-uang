// lib/screens/goal_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/financial_goal_model.dart';
import '../models/goal_record_model.dart';
import '../services/api_service.dart';
import 'add_goal_record_screen.dart';

/// Detail tujuan finansial + riwayat setoran + progress bar.
class GoalDetailScreen extends StatefulWidget {
  final FinancialGoal goal;

  const GoalDetailScreen({super.key, required this.goal});

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  List<GoalRecord> _records = [];
  bool _isLoading = true;
  late FinancialGoal _goal;

  @override
  void initState() {
    super.initState();
    _goal = widget.goal;
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getGoalRecords(_goal.id);
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        _records = data.map((json) => GoalRecord.fromJson(json)).toList();
        _records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  void _addRecord() async {
    final result = await Navigator.of(context).push<GoalRecord>(
      MaterialPageRoute(
        builder: (context) => AddGoalRecordScreen(goalId: _goal.id),
      ),
    );
    if (result != null) {
      // Update local goal danaTerkumpul
      setState(() {
        _goal = _goal.copyWith(
          danaTerkumpul: _goal.danaTerkumpul + result.nominal,
        );
      });
      _loadRecords();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final progress = _goal.targetNominal > 0
        ? (_goal.danaTerkumpul / _goal.targetNominal).clamp(0.0, 1.0)
        : 0.0;
    final remaining = _goal.targetNominal - _goal.danaTerkumpul;
    final daysLeft = _goal.targetTanggal.difference(DateTime.now()).inDays;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tujuan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      _goal.namaTujuan,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    if (_goal.deskripsiTujuan != null &&
                        _goal.deskripsiTujuan!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        _goal.deskripsiTujuan!,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Progress indicator
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 10,
                            backgroundColor: Colors.blue.shade100,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress >= 1.0 ? Colors.green : Colors.blue,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              '${(progress * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: progress >= 1.0
                                    ? Colors.green
                                    : Colors.blue,
                              ),
                            ),
                            const Text('Tercapai',
                                style: TextStyle(fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoColumn('Terkumpul',
                            formatCurrency.format(_goal.danaTerkumpul)),
                        _infoColumn(
                            'Target', formatCurrency.format(_goal.targetNominal)),
                        _infoColumn(
                          'Sisa',
                          formatCurrency.format(remaining > 0 ? remaining : 0),
                          color: remaining > 0 ? Colors.red : Colors.green,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          daysLeft > 0
                              ? '$daysLeft hari lagi (${DateFormat('d MMM yyyy').format(_goal.targetTanggal)})'
                              : daysLeft == 0
                                  ? 'Target hari ini!'
                                  : 'Target terlewat ${-daysLeft} hari',
                          style: TextStyle(
                            color: daysLeft <= 0 ? Colors.red : Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Riwayat Setoran
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Setoran',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Setor'),
                  onPressed: _addRecord,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _records.isEmpty
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'Belum ada setoran.\nTekan "Setor" untuk menambah.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 14),
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _records.length,
                        itemBuilder: (context, index) {
                          final record = _records[index];
                          return _buildRecordTile(record, formatCurrency);
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _infoColumn(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildRecordTile(GoalRecord record, NumberFormat formatCurrency) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: const Icon(Icons.add, color: Colors.green),
        ),
        title: Text(
          '+ ${formatCurrency.format(record.nominal)}',
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.green),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (record.catatan != null && record.catatan!.isNotEmpty)
              Text(record.catatan!),
            Text(
              DateFormat('d MMM yyyy, HH:mm').format(record.createdAt),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}
