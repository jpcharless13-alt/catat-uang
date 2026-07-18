// lib/screens/tag_stats_screen.dart

import 'package:catat_uang/models/tag_model.dart';
import 'package:catat_uang/services/tag_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Layar statistik detail untuk satu tag.
/// Menampilkan pie chart, tren, top kategori, dan filter tanggal.
class TagStatsScreen extends StatefulWidget {
  final Tag tag;

  const TagStatsScreen({super.key, required this.tag});

  @override
  State<TagStatsScreen> createState() => _TagStatsScreenState();
}

class _TagStatsScreenState extends State<TagStatsScreen> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final stats = await TagService.getTagStats(
      widget.tag.id,
      startDate: _startDate?.toIso8601String(),
      endDate: _endDate?.toIso8601String(),
    );
    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadStats();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: Text('#${widget.tag.nama}'),
        actions: [
          IconButton(
            icon: Icon(
              _startDate != null ? Icons.date_range : Icons.date_range_outlined,
              color: _startDate != null ? Theme.of(context).primaryColor : null,
            ),
            tooltip: 'Filter Tanggal',
            onPressed: _selectDateRange,
          ),
          if (_startDate != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Hapus Filter',
              onPressed: () {
                setState(() {
                  _startDate = null;
                  _endDate = null;
                });
                _loadStats();
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stats == null
              ? const Center(
                  child: Text(
                    'Gagal memuat statistik.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadStats,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Filter date indicator
                      if (_startDate != null && _endDate != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.filter_list,
                                  size: 14, color: Colors.blue.shade700),
                              const SizedBox(width: 6),
                              Text(
                                '${DateFormat('d MMM yyyy').format(_startDate!)} - ${DateFormat('d MMM yyyy').format(_endDate!)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Summary cards
                      _buildSummarySection(formatCurrency),

                      const SizedBox(height: 20),

                      // Top kategori
                      _buildCategoryBreakdown(formatCurrency),

                      const SizedBox(height: 20),

                      // Weekly trend
                      _buildWeeklyTrend(formatCurrency),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSummarySection(NumberFormat formatCurrency) {
    final totals = _stats!['totals'];
    final totalTransactions = totals['total_transactions'] ?? 0;
    final totalNominal = (totals['total_nominal'] ?? 0).toDouble();
    final avgNominal = (totals['avg_nominal'] ?? 0).toDouble();

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.receipt_long,
            label: 'Total Transaksi',
            value: '$totalTransactions',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.payments,
            label: 'Total Nominal',
            value: formatCurrency.format(totalNominal),
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.analytics,
            label: 'Rata-rata',
            value: formatCurrency.format(avgNominal),
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(NumberFormat formatCurrency) {
    final categories = _stats!['by_category'] as List<dynamic>? ?? [];

    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxTotal = categories
        .map((c) => (c['total'] ?? 0).toDouble())
        .fold<double>(0, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pengeluaran per Kategori',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...categories.map((cat) {
          final nama = cat['kategori'] ?? '';
          final total = (cat['total'] ?? 0).toDouble();
          final count = cat['count'] ?? 0;
          final ratio = maxTotal > 0 ? total / maxTotal : 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(nama,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                    Text(
                      '${formatCurrency.format(total)} ($count trx)',
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      _categoryColor(nama),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWeeklyTrend(NumberFormat formatCurrency) {
    final weeks = _stats!['weekly_trend'] as List<dynamic>? ?? [];

    if (weeks.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxTotal = weeks
        .map((w) => (w['total'] ?? 0).toDouble())
        .fold<double>(0, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tren Mingguan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: weeks.map((week) {
              final total = (week['total'] ?? 0).toDouble();
              final ratio = maxTotal > 0 ? total / maxTotal : 0.0;
              final weekDate = DateTime.tryParse(week['week'] ?? '');
              final label = weekDate != null
                  ? DateFormat('d/M').format(weekDate)
                  : '?';

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        formatCurrency.format(total),
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey.shade600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: (ratio * 100).clamp(4.0, 100.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .primaryColor
                              .withAlpha(180),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Color _categoryColor(String nama) {
    final hash = nama.codeUnits.fold<int>(0, (prev, c) => prev * 31 + c);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.6, 0.5).toColor();
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
