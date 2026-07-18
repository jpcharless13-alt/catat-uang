// lib/screens/add_edit_tagihan_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/safe_balance_model.dart';

/// Layar untuk menambah atau mengedit tagihan dengan cycle type periodic.
class AddEditTagihanScreen extends StatefulWidget {
  final Tagihan? tagihan;

  const AddEditTagihanScreen({super.key, this.tagihan});

  @override
  State<AddEditTagihanScreen> createState() => _AddEditTagihanScreenState();
}

class _AddEditTagihanScreenState extends State<AddEditTagihanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nominalController = TextEditingController();
  late bool _isEditing;
  DateTime? _selectedDate;

  // Periodic bill fields
  String _cycleType = 'monthly';
  int _cycleInterval = 1;
  bool _indefinitely = true;
  int? _totalBills;
  String _status = 'active';

  final List<String> _cycleTypes = [
    'daily',
    'weekly',
    'monthly',
    'yearly',
    'custom',
  ];

  final Map<String, String> _cycleLabels = {
    'daily': 'Harian',
    'weekly': 'Mingguan',
    'monthly': 'Bulanan',
    'yearly': 'Tahunan',
    'custom': 'Custom',
  };

  @override
  void initState() {
    super.initState();
    _isEditing = widget.tagihan != null;
    if (_isEditing && widget.tagihan != null) {
      _namaController.text = widget.tagihan!.nama;
      _nominalController.text = widget.tagihan!.nominal.toString();
      _selectedDate = widget.tagihan!.tanggalJatuhTempo;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final tagihan = Tagihan(
      id: _isEditing ? widget.tagihan!.id : const Uuid().v4(),
      nama: _namaController.text.trim(),
      nominal: double.tryParse(_nominalController.text) ?? 0,
      tanggalJatuhTempo: _selectedDate,
      sudahDibayar: _isEditing ? widget.tagihan!.sudahDibayar : false,
    );

    Navigator.of(context).pop(tagihan);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Tagihan' : 'Tambah Tagihan'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _save),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Tagihan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.receipt),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nominalController,
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.money),
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              // Cycle Type
              const Text('Frekuensi Tagihan',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _cycleTypes.map((type) {
                  return ChoiceChip(
                    label: Text(_cycleLabels[type]!),
                    selected: _cycleType == type,
                    onSelected: (_) => setState(() => _cycleType = type),
                  );
                }).toList(),
              ),
              if (_cycleType == 'custom') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Setiap '),
                    SizedBox(
                      width: 60,
                      child: TextFormField(
                        initialValue: _cycleInterval.toString(),
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        onChanged: (v) =>
                            _cycleInterval = int.tryParse(v) ?? 1,
                      ),
                    ),
                    const Text(' hari'),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              // Next Bill Date
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  _selectedDate != null
                      ? 'Jatuh Tempo: ${DateFormat('d MMM yyyy').format(_selectedDate!)}'
                      : 'Pilih Tanggal Jatuh Tempo',
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                onTap: _selectDate,
              ),
              const SizedBox(height: 16),
              // Indefinitely toggle
              SwitchListTile(
                title: const Text('Tagihan Tanpa Batas'),
                subtitle: const Text('Tagihan berulang terus-menerus'),
                value: _indefinitely,
                onChanged: (v) => setState(() {
                  _indefinitely = v;
                  if (v) _totalBills = null;
                }),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              if (!_indefinitely) ...[
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Total Tagihan',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.repeat),
                    helperText: 'Jumlah total tagihan yang harus dibayar',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (v) => _totalBills = int.tryParse(v),
                ),
              ],
              const SizedBox(height: 16),
              // Status
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.toggle_on),
                ),
                items: ['active', 'paused', 'completed']
                    .map((v) => DropdownMenuItem(
                          value: v,
                          child: Text(v[0].toUpperCase() + v.substring(1)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'Perbarui' : 'Simpan'),
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

