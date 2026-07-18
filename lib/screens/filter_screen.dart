import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FilterScreen extends StatefulWidget {
  final String selectedCategory;
  final String selectedDatePreset;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<String> allCategories;

  const FilterScreen({
    super.key,
    required this.selectedCategory,
    required this.selectedDatePreset,
    required this.startDate,
    required this.endDate,
    required this.allCategories,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late String _selectedCategory;
  late String _selectedDatePreset;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
    _selectedDatePreset = widget.selectedDatePreset;
    _startDate = widget.startDate;
    _endDate = widget.endDate;
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(
        start: _startDate ?? DateTime.now().subtract(const Duration(days: 7)),
        end: _endDate ?? DateTime.now(),
      ),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Widget _buildSmallDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
      items: items
          .map((v) => DropdownMenuItem<String>(
                value: v,
                child: Text(
                  v,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '-';
    return DateFormat('dd MMM yyyy').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Semua Kategori', ...widget.allCategories];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Transaksi'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedCategory = 'Semua Kategori';
                _selectedDatePreset = 'Bulan ini';
                _startDate = null;
                _endDate = null;
              });
            },
            child: const Text('Reset'),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _buildSmallDropdown(
              label: 'Periode',
              value: _selectedDatePreset,
              items: const [
                'Hari ini',
                'Bulan ini',
                'Tahun ini',
                'Pilih Rentang...'
              ],
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _selectedDatePreset = v;
                });
              },
            ),
            const SizedBox(height: 12),
            if (_selectedDatePreset == 'Pilih Rentang...') ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pickDateRange,
                      child: Text(
                          '${_formatDate(_startDate)} - ${_formatDate(_endDate)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            _buildSmallDropdown(
              label: 'Kategori',
              value: _selectedCategory,
              items: categories,
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _selectedCategory = v;
                });
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop({
                    'selectedCategory': _selectedCategory,
                    'selectedDatePreset': _selectedDatePreset,
                    'startDate': _startDate?.toIso8601String(),
                    'endDate': _endDate?.toIso8601String(),
                  });
                },
                icon: const Icon(Icons.check),
                label: const Text('Terapkan'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
