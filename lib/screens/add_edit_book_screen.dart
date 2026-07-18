// lib/screens/add_edit_book_screen.dart

import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../services/api_service.dart';
import 'package:uuid/uuid.dart';

/// Layar untuk menambah atau mengedit buku akun.
class AddEditBookScreen extends StatefulWidget {
  final AccountBook? book;

  const AddEditBookScreen({super.key, this.book});

  @override
  State<AddEditBookScreen> createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  late bool _isEditing;
  String _selectedIcon = 'book';
  bool _isDefault = false;
  bool _isSaving = false;

  final Map<String, IconData> _iconMap = {
    'book': Icons.book,
    'business': Icons.business,
    'store': Icons.store,
    'home': Icons.home,
    'school': Icons.school,
    'work': Icons.work,
    'folder': Icons.folder,
    'account_balance': Icons.account_balance,
    'savings': Icons.savings,
  };

  @override
  void initState() {
    super.initState();
    _isEditing = widget.book != null;
    if (_isEditing) {
      _namaController.text = widget.book!.nama;
      _deskripsiController.text = widget.book!.deskripsi ?? '';
      _selectedIcon = widget.book!.icon;
      _isDefault = widget.book!.isDefault;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final data = {
      'nama': _namaController.text.trim(),
      'icon': _selectedIcon,
      'deskripsi': _deskripsiController.text.trim().isNotEmpty
          ? _deskripsiController.text.trim()
          : null,
      'is_default': _isDefault,
    };

    Map<String, dynamic> response;
    if (_isEditing) {
      response = await ApiService.updateBook(widget.book!.id, data);
    } else {
      response = await ApiService.createBook(data);
    }

    setState(() => _isSaving = false);

    if (response['success'] == true) {
      final bookData = response['data']['data'] ?? response['data'];
      final book = AccountBook.fromJson(bookData is Map<String, dynamic> ? bookData : data);
      if (mounted) Navigator.of(context).pop(book);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${response['error'] ?? 'Unknown error'}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Buku' : 'Tambah Buku'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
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
                  labelText: 'Nama Buku (e.g., FKS, KIDZCLUSIVE, Cafe)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deskripsiController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              const Text('Ikon Buku', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _iconMap.entries.map((entry) {
                  final isSelected = _selectedIcon == entry.key;
                  return ChoiceChip(
                    label: Icon(entry.value, size: 20),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedIcon = entry.key),
                    selectedColor: Colors.blue.shade100,
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Jadikan Buku Default'),
                subtitle: const Text('Buku default dipilih otomatis saat membuat transaksi'),
                value: _isDefault,
                onChanged: (v) => setState(() => _isDefault = v),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'Perbarui Buku' : 'Simpan Buku'),
                  onPressed: _isSaving ? null : _save,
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
