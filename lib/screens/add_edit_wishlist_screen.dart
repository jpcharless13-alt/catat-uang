// lib/screens/add_edit_wishlist_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/wishlist_model.dart';
import '../services/api_service.dart';

/// Form tambah/edit wishlist.
class AddEditWishlistScreen extends StatefulWidget {
  final Wishlist? wishlist;

  const AddEditWishlistScreen({super.key, this.wishlist});

  @override
  State<AddEditWishlistScreen> createState() => _AddEditWishlistScreenState();
}

class _AddEditWishlistScreenState extends State<AddEditWishlistScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _linkController = TextEditingController();
  late bool _isEditing;
  String _status = 'wanted';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.wishlist != null;
    if (_isEditing) {
      _namaController.text = widget.wishlist!.nama;
      _hargaController.text = widget.wishlist!.targetHarga?.toString() ?? '';
      _deskripsiController.text = widget.wishlist!.deskripsi ?? '';
      _linkController.text = widget.wishlist!.linkUrl ?? '';
      _status = widget.wishlist!.status;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final data = {
      'nama': _namaController.text.trim(),
      'target_harga': _hargaController.text.isNotEmpty
          ? double.tryParse(_hargaController.text)
          : null,
      'deskripsi': _deskripsiController.text.trim().isNotEmpty
          ? _deskripsiController.text.trim()
          : null,
      'link_url': _linkController.text.trim().isNotEmpty
          ? _linkController.text.trim()
          : null,
      'status': _status,
    };

    Map<String, dynamic> response;
    if (_isEditing) {
      response = await ApiService.updateWishlist(widget.wishlist!.id, data);
    } else {
      response = await ApiService.createWishlist(data);
    }

    setState(() => _isSaving = false);

    if (response['success'] == true) {
      final wishlistData = response['data']['data'] ?? response['data'];
      final wishlist = Wishlist.fromJson(
          wishlistData is Map<String, dynamic> ? wishlistData : data);
      if (mounted) Navigator.of(context).pop(wishlist);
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
        title: Text(_isEditing ? 'Edit Wishlist' : 'Tambah Wishlist'),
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
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.card_giftcard),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hargaController,
                decoration: const InputDecoration(
                  labelText: 'Target Harga (opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.money),
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
              TextFormField(
                controller: _linkController,
                decoration: const InputDecoration(
                  labelText: 'Link URL (opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.link),
                  hintText: 'https://...',
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              if (_isEditing) ...[
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.flag),
                  ),
                  items: ['wanted', 'bought', 'cancelled']
                      .map((v) => DropdownMenuItem(
                            value: v,
                            child: Text(_statusLabel(v)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _status = v!),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'Perbarui' : 'Simpan'),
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

  String _statusLabel(String status) {
    switch (status) {
      case 'wanted':
        return 'Mau Dibeli';
      case 'bought':
        return 'Sudah Dibeli';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }
}
