// lib/screens/add_edit_goal_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart'; // Import UUID
import '../models/financial_goal_model.dart';

/// Layar untuk menambah atau mengedit detail tujuan finansial.
class AddEditGoalScreen extends StatefulWidget {
  final FinancialGoal? goal; // Tujuan finansial yang akan diedit (opsional)

  const AddEditGoalScreen({
    super.key,
    this.goal,
  });

  @override
  State<AddEditGoalScreen> createState() => _AddEditGoalScreenState();
}

class _AddEditGoalScreenState extends State<AddEditGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late bool _isEditing; // Menandakan apakah dalam mode edit
  final _namaController = TextEditingController();
  final _targetNominalController = TextEditingController();
  final _deskripsiTujuanController =
      TextEditingController(); // Controller untuk deskripsi
  int? _selectedPrioritas; // Prioritas tujuan
  DateTime? _selectedTargetDate;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.goal != null;
    if (_isEditing && widget.goal != null) {
      _namaController.text = widget.goal!.namaTujuan;
      _targetNominalController.text = widget.goal!.targetNominal.toString();
      _deskripsiTujuanController.text = widget.goal!.deskripsiTujuan ?? '';
      _selectedPrioritas = widget.goal!.prioritas;
      _selectedTargetDate = widget.goal!.targetTanggal;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _targetNominalController.dispose();
    _deskripsiTujuanController.dispose();
    super.dispose();
  }

  /// Memilih tanggal target menggunakan date picker.
  Future<void> _selectTargetDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedTargetDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedTargetDate) {
      setState(() {
        _selectedTargetDate = picked;
      });
    }
  }

  /// Menyimpan form dan mengembalikan objek FinancialGoal.
  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    if (_selectedTargetDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Tanggal target tidak boleh kosong.'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    final newGoal = FinancialGoal(
      id: _isEditing
          ? widget.goal!.id
          : const Uuid()
              .v4(), // Pertahankan ID jika edit, buat baru jika tambah
      namaTujuan: _namaController.text.trim(),
      targetNominal: double.tryParse(_targetNominalController.text) ?? 0.0,
      danaTerkumpul: _isEditing ? widget.goal!.danaTerkumpul : 0.0,
      targetTanggal: _selectedTargetDate!,
      deskripsiTujuan: _deskripsiTujuanController.text.trim().isEmpty
          ? null
          : _deskripsiTujuanController.text.trim(),
      prioritas: _selectedPrioritas,
    );

    Navigator.of(context).pop(
        newGoal); // Kembali dengan objek tujuan yang sudah diperbarui/dibuat
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Tujuan' : 'Tambah Tujuan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _submitForm,
            tooltip: 'Simpan Tujuan',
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
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tujuan (e.g., Dana Liburan)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama tujuan tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _targetNominalController,
                  decoration: const InputDecoration(
                    labelText: 'Target Nominal',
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
                      return 'Target nominal tidak boleh kosong';
                    }
                    if ((double.tryParse(value) ?? 0.0) <= 0) {
                      return 'Nominal harus lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _deskripsiTujuanController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Tujuan (Opsional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _selectedPrioritas,
                  decoration: const InputDecoration(
                    labelText: 'Prioritas (Opsional)',
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text('Pilih Prioritas'),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('1 - Tinggi')),
                    DropdownMenuItem(value: 2, child: Text('2 - Sedang')),
                    DropdownMenuItem(value: 3, child: Text('3 - Rendah')),
                  ],
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedPrioritas = newValue;
                    });
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _selectTargetDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Target',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          _selectedTargetDate == null
                              ? 'Pilih Tanggal'
                              : DateFormat('d MMMM yyyy', 'id_ID')
                                  .format(_selectedTargetDate!),
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Tujuan'),
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 15),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
