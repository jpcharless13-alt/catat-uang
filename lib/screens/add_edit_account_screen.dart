// lib/screens/add_edit_account_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../models/account_model.dart';

/// Layar untuk menambah atau mengedit detail akun keuangan.
class AddEditAccountScreen extends StatefulWidget {
  final Account? account; // Akun yang akan diedit (opsional)

  const AddEditAccountScreen({super.key, this.account});

  @override
  State<AddEditAccountScreen> createState() => _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends State<AddEditAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late bool _isEditing; // Menandakan apakah dalam mode edit
  late Account _editedAccount; // Objek akun yang sedang diedit/dibuat

  final _namaAkunController = TextEditingController();
  final _saldoAwalController = TextEditingController();
  String _selectedTipeAkun = 'Cash'; // Tipe akun default
  String _selectedAccountType = 'cash'; // Tipe akun detail
  String _selectedIcon = 'account_balance_wallet'; // Icon default

  // Mapping tipe akun detail → icon dan label
  static const Map<String, Map<String, dynamic>> _accountTypes = {
    'cash': {'label': 'Kas / Tunai', 'icon': 'money', 'tipeAkun': 'Cash'},
    'credit_card': {'label': 'Kartu Kredit', 'icon': 'credit_card', 'tipeAkun': 'Credit Card'},
    'virtual': {'label': 'E-Wallet / Virtual', 'icon': 'account_balance_wallet', 'tipeAkun': 'E-Wallet'},
    'deposit': {'label': 'Deposito', 'icon': 'savings', 'tipeAkun': 'Bank'},
    'investment': {'label': 'Investasi', 'icon': 'trending_up', 'tipeAkun': 'Investment'},
    'loan': {'label': 'Pinjaman (Hutang)', 'icon': 'money_off', 'tipeAkun': 'Loan'},
    'receivable': {'label': 'Piutang', 'icon': 'receipt_long', 'tipeAkun': 'Receivable'},
    'other': {'label': 'Lainnya', 'icon': 'account_balance', 'tipeAkun': 'Other'},
  };

  @override
  void initState() {
    super.initState();
    _isEditing = widget.account != null;
    if (_isEditing) {
      _editedAccount = widget.account!;
      _namaAkunController.text = _editedAccount.namaAkun;
      _saldoAwalController.text = _editedAccount.saldoAwal.toString();
      _selectedTipeAkun = _editedAccount.tipeAkun;
      _selectedAccountType = _editedAccount.accountType;
      _selectedIcon = _editedAccount.icon;
    } else {
      _editedAccount = Account.empty(); // Buat akun kosong jika mode tambah
    }
  }

  @override
  void dispose() {
    _namaAkunController.dispose();
    _saldoAwalController.dispose();
    super.dispose();
  }

  /// Menyimpan form dan mengembalikan objek Account.
  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    final newAccount = _editedAccount.copyWith(
      id: _isEditing
          ? _editedAccount.id
          : const Uuid()
              .v4(), // Pertahankan ID jika edit, buat baru jika tambah
      namaAkun: _namaAkunController.text.trim(),
      tipeAkun: _selectedTipeAkun,
      saldoAwal: double.tryParse(_saldoAwalController.text) ?? 0.0,
      saldoSaatIni: _isEditing
          ? (_editedAccount.saldoSaatIni -
              _editedAccount.saldoAwal +
              (double.tryParse(_saldoAwalController.text) ?? 0.0))
          : (double.tryParse(_saldoAwalController.text) ??
              0.0), // Sesuaikan saldoSaatIni jika saldoAwal berubah
      createdAt: _isEditing ? _editedAccount.createdAt : DateTime.now(),
      userId: 'default_user', // Placeholder untuk userId
      accountType: _selectedAccountType,
      icon: _selectedIcon,
    );

    Navigator.of(context).pop(
        newAccount); // Kembali dengan objek akun yang sudah diperbarui/dibuat
  }

  /// Helper untuk mendapatkan IconData dari nama icon string.
  static IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'money':
        return Icons.money;
      case 'credit_card':
        return Icons.credit_card;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      case 'savings':
        return Icons.savings;
      case 'trending_up':
        return Icons.trending_up;
      case 'money_off':
        return Icons.money_off;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'account_balance':
        return Icons.account_balance;
      default:
        return Icons.account_balance_wallet;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Akun' : 'Tambah Akun Baru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _submitForm,
            tooltip: 'Simpan Akun',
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
                  controller: _namaAkunController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Akun (e.g., Tabungan BCA, Cash Dompet)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama akun tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedAccountType,
                  decoration: const InputDecoration(
                    labelText: 'Tipe Akun',
                    border: OutlineInputBorder(),
                  ),
                  items: _accountTypes.entries.map((entry) {
                    return DropdownMenuItem<String>(
                      value: entry.key,
                      child: Row(
                        children: [
                          Icon(
                            _getIconData(entry.value['icon']),
                            size: 20,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Text(entry.value['label']),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedAccountType = newValue;
                        _selectedTipeAkun = _accountTypes[newValue]!['tipeAkun'];
                        _selectedIcon = _accountTypes[newValue]!['icon'];
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _saldoAwalController,
                  decoration: const InputDecoration(
                    labelText: 'Saldo Awal',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}')), // Hanya angka dan desimal
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Saldo awal tidak boleh kosong';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Masukkan angka yang valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Akun'),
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
