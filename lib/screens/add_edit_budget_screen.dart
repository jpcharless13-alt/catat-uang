// lib/screens/add_edit_budget_screen.dart

import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

/// Layar untuk menambah atau mengedit detail anggaran.
/// Fase 2: tambah periode, flexibility, carry over, notifikasi.
class AddEditBudgetScreen extends StatefulWidget {
  final Budget? budget;
  final List<String> expenseCategories;

  const AddEditBudgetScreen({
    super.key,
    this.budget,
    required this.expenseCategories,
  });

  @override
  State<AddEditBudgetScreen> createState() => _AddEditBudgetScreenState();
}

class _AddEditBudgetScreenState extends State<AddEditBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  late Budget _editedBudget;
  late bool _isEditing;
  final _anggaranController = TextEditingController();
  final _flexibilityController = TextEditingController();
  final _maxCarryOverController = TextEditingController();
  String? _selectedKategori;
  String _selectedPeriodType = 'monthly';
  bool _allowCarryOver = false;
  bool _notificationEnabled = true;
  List<String> _categories = [];
  bool _categoriesLoaded = false;

  static const _periodOptions = [
    {'value': 'weekly', 'label': 'Mingguan'},
    {'value': 'monthly', 'label': 'Bulanan'},
    {'value': 'yearly', 'label': 'Tahunan'},
    {'value': 'custom', 'label': 'Custom'},
  ];

  @override
  void initState() {
    super.initState();
    _isEditing = widget.budget != null;
    if (_isEditing) {
      _editedBudget = widget.budget!;
      _anggaranController.text = _editedBudget.totalAnggaran.toString();
      _selectedKategori = _editedBudget.kategori;
      _selectedPeriodType = _editedBudget.periodType ?? 'monthly';
      _allowCarryOver = _editedBudget.allowCarryOver ?? false;
      _notificationEnabled = _editedBudget.notificationEnabled ?? true;
      _flexibilityController.text =
          (_editedBudget.flexibilityPercent ?? 10.0).toString();
      if (_editedBudget.maxCarryOverAmount != null) {
        _maxCarryOverController.text =
            _editedBudget.maxCarryOverAmount.toString();
      }
    } else {
      _editedBudget = Budget.empty();
      _flexibilityController.text = '10';
    }

    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final response = await ApiService.getCategories();
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        final allCategories =
            data.map<String>((json) => json['nama'] as String).toList();
        setState(() {
          _categories = allCategories;
          _categoriesLoaded = true;
          if (_selectedKategori != null &&
              !_categories.contains(_selectedKategori)) {
            _categories.insert(0, _selectedKategori!);
          }
        });
      } else {
        setState(() {
          _categories = widget.expenseCategories;
          _categoriesLoaded = true;
        });
      }
    } catch (e) {
      setState(() {
        _categories = widget.expenseCategories;
        _categoriesLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _anggaranController.dispose();
    _flexibilityController.dispose();
    _maxCarryOverController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_selectedKategori == null || _selectedKategori!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kategori terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final finalBudget = _editedBudget.copyWith(
      id: _isEditing ? _editedBudget.id : const Uuid().v4(),
      kategori: _selectedKategori!,
      totalAnggaran: double.tryParse(_anggaranController.text) ?? 0.0,
      tanggalMulai: _isEditing ? _editedBudget.tanggalMulai : DateTime.now(),
      userId: 'default_user',
      periodType: _selectedPeriodType,
      flexibilityPercent:
          double.tryParse(_flexibilityController.text) ?? 10.0,
      allowCarryOver: _allowCarryOver,
      maxCarryOverAmount: _allowCarryOver
          ? double.tryParse(_maxCarryOverController.text)
          : null,
      notificationEnabled: _notificationEnabled,
      periode: _periodLabel(_selectedPeriodType),
    );

    if (mounted) {
      Navigator.of(context).pop(finalBudget);
    }
  }

  String _periodLabel(String type) {
    switch (type) {
      case 'weekly':
        return 'Mingguan';
      case 'yearly':
        return 'Tahunan';
      case 'custom':
        return 'Custom';
      default:
        return 'Bulanan';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Anggaran' : 'Tambah Anggaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _submitForm,
            tooltip: 'Simpan Anggaran',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kategori
                if (!_categoriesLoaded)
                  const Center(child: CircularProgressIndicator())
                else
                  DropdownButtonFormField<String>(
                    value: _selectedKategori,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Pengeluaran',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Pilih kategori'),
                    items:
                        _categories.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedKategori = newValue;
                      });
                    },
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Kategori tidak boleh kosong'
                        : null,
                  ),
                const SizedBox(height: 16),

                // Anggaran
                TextFormField(
                  controller: _anggaranController,
                  decoration: const InputDecoration(
                    labelText: 'Total Anggaran',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jumlah anggaran tidak boleh kosong';
                    }
                    if ((double.tryParse(value) ?? 0.0) <= 0) {
                      return 'Jumlah harus lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Periode
                DropdownButtonFormField<String>(
                  value: _selectedPeriodType,
                  decoration: const InputDecoration(
                    labelText: 'Periode',
                    border: OutlineInputBorder(),
                  ),
                  items: _periodOptions
                      .map((p) => DropdownMenuItem(
                            value: p['value'],
                            child: Text(p['label']!),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedPeriodType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Flexibility percent
                TextFormField(
                  controller: _flexibilityController,
                  decoration: const InputDecoration(
                    labelText: 'Fleksibilitas (%)',
                    hintText: '10',
                    suffixText: '%',
                    border: OutlineInputBorder(),
                    helperText:
                        'Boleh over budget sampai persen ini tanpa warning keras',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                ),
                const SizedBox(height: 16),

                // Carry over toggle
                SwitchListTile(
                  title: const Text('Bawa sisa ke periode depan'),
                  subtitle: const Text(
                      'Sisa budget bulan ini ditambahkan ke budget bulan depan'),
                  value: _allowCarryOver,
                  onChanged: (value) {
                    setState(() => _allowCarryOver = value);
                  },
                  contentPadding: EdgeInsets.zero,
                ),

                // Max carry over amount
                if (_allowCarryOver) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _maxCarryOverController,
                    decoration: const InputDecoration(
                      labelText: 'Maksimum Carry Over (Opsional)',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                      helperText: 'Kosongkan jika tidak ada batas',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                  ),
                ],

                const SizedBox(height: 8),

                // Notification toggle
                SwitchListTile(
                  title: const Text('Kirim notifikasi kalau hampir habis'),
                  subtitle: const Text(
                      'Peringatan otomatis saat budget mencapai 80%'),
                  value: _notificationEnabled,
                  onChanged: (value) {
                    setState(() => _notificationEnabled = value);
                  },
                  contentPadding: EdgeInsets.zero,
                ),

                const SizedBox(height: 30),

                // Save button
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Anggaran'),
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 15),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
