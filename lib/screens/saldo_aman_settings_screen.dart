// lib/screens/saldo_aman_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/safe_balance_model.dart';

/// Screen pengaturan Saldo Aman: tanggal uang masuk, tagihan, target tabungan.
class SaldoAmanSettingsScreen extends StatefulWidget {
  const SaldoAmanSettingsScreen({super.key});

  @override
  State<SaldoAmanSettingsScreen> createState() =>
      _SaldoAmanSettingsScreenState();
}

class _SaldoAmanSettingsScreenState extends State<SaldoAmanSettingsScreen> {
  late Box<SaldoAmanConfig> _box;
  late SaldoAmanConfig _config;

  @override
  void initState() {
    super.initState();
    _box = Hive.box<SaldoAmanConfig>('saldo_aman');
    if (_box.isNotEmpty) {
      _config = _box.values.first;
    } else {
      _config = SaldoAmanConfig.empty();
      _box.put(_config.id, _config);
    }
  }

  void _saveConfig() {
    _box.put(_config.id, _config);
  }

  Future<void> _pickTanggalMasukUang() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _config.tanggalMasukUang ??
          DateTime.now().add(const Duration(days: 14)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Tanggal Uang Masuk Berikutnya',
    );
    if (picked != null) {
      setState(() {
        _config = _config.copyWith(tanggalMasukUang: picked);
        _saveConfig();
      });
    }
  }

  void _toggleActive(bool value) {
    setState(() {
      _config = _config.copyWith(isActive: value);
      _saveConfig();
    });
  }

  void _editTargetTabungan() {
    final controller = TextEditingController(
      text: _config.targetTabungan > 0
          ? _config.targetTabungan.toStringAsFixed(0)
          : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Target Tabungan'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            prefixText: 'Rp ',
            hintText: '0 (kosongkan jika tidak ada)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? 0;
              setState(() {
                _config = _config.copyWith(targetTabungan: val);
                _saveConfig();
              });
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _addTagihan() {
    _showTagihanDialog(null);
  }

  void _editTagihan(int index) {
    _showTagihanDialog(index);
  }

  void _showTagihanDialog(int? index) {
    final isEdit = index != null;
    final existing = isEdit ? _config.tagihanWajib[index] : null;

    final namaController =
        TextEditingController(text: existing?.nama ?? '');
    final nominalController = TextEditingController(
      text: existing != null && existing.nominal > 0
          ? existing.nominal.toStringAsFixed(0)
          : '',
    );
    DateTime? tanggalJatuhTempo = existing?.tanggalJatuhTempo;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Edit Tagihan' : 'Tambah Tagihan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tagihan',
                    hintText: 'contoh: Sewa Tempat, Listrik',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nominalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Nominal',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tanggalJatuhTempo != null
                            ? 'Jatuh tempo: ${DateFormat('dd MMM yyyy', 'id_ID').format(tanggalJatuhTempo!)}'
                            : 'Jatuh tempo: tidak diset',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade600),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: tanggalJatuhTempo ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setDialogState(() => tanggalJatuhTempo = picked);
                        }
                      },
                      child: const Text('Pilih Tanggal'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            if (isEdit)
              TextButton(
                onPressed: () {
                  final newList = List<Tagihan>.from(_config.tagihanWajib);
                  newList.removeAt(index);
                  setState(() {
                    _config =
                        _config.copyWith(tagihanWajib: newList);
                    _saveConfig();
                  });
                  Navigator.pop(ctx);
                },
                child: Text('Hapus',
                    style: TextStyle(color: Colors.red.shade600)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final nama = namaController.text.trim();
                final nominal =
                    double.tryParse(nominalController.text) ?? 0;
                if (nama.isEmpty || nominal <= 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Isi nama dan nominal tagihan.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                final tagihan = Tagihan(
                  id: existing?.id ?? const Uuid().v4(),
                  nama: nama,
                  nominal: nominal,
                  tanggalJatuhTempo: tanggalJatuhTempo,
                  sudahDibayar: existing?.sudahDibayar ?? false,
                );

                final newList = List<Tagihan>.from(_config.tagihanWajib);
                if (isEdit) {
                  newList[index] = tagihan;
                } else {
                  newList.add(tagihan);
                }

                setState(() {
                  _config = _config.copyWith(tagihanWajib: newList);
                  _saveConfig();
                });
                Navigator.pop(ctx);
              },
              child: Text(isEdit ? 'Simpan' : 'Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleTagihanDibayar(int index, bool value) {
    final newList = List<Tagihan>.from(_config.tagihanWajib);
    newList[index] = newList[index].copyWith(sudahDibayar: value);
    setState(() {
      _config = _config.copyWith(tagihanWajib: newList);
      _saveConfig();
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Saldo Aman'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Toggle aktif/nonaktif
          Card(
            child: SwitchListTile(
              title: const Text('Aktifkan Saldo Aman'),
              subtitle: const Text(
                  'Tampilkan kartu Saldo Aman di beranda dan hitung batas harian.'),
              value: _config.isActive,
              onChanged: _toggleActive,
              secondary: Icon(
                _config.isActive
                    ? Icons.shield_outlined
                    : Icons.shield_outlined,
                color: _config.isActive ? Colors.green : Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Tanggal uang masuk
          Card(
            child: ListTile(
              leading:
                  Icon(Icons.calendar_month, color: Colors.blue.shade700),
              title: const Text('Tanggal Uang Masuk Berikutnya'),
              subtitle: Text(
                _config.tanggalMasukUang != null
                    ? dateFormat.format(_config.tanggalMasukUang!)
                    : 'Belum diset (default: 30 hari)',
                style: TextStyle(
                  color: _config.tanggalMasukUang != null
                      ? Colors.grey.shade700
                      : Colors.orange.shade600,
                ),
              ),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickTanggalMasukUang,
            ),
          ),
          const SizedBox(height: 8),

          // Target tabungan
          Card(
            child: ListTile(
              leading: Icon(Icons.savings_outlined,
                  color: Colors.green.shade700),
              title: const Text('Target Tabungan'),
              subtitle: Text(
                _config.targetTabungan > 0
                    ? formatCurrency.format(_config.targetTabungan)
                    : 'Tidak diset',
                style: TextStyle(
                  color: _config.targetTabungan > 0
                      ? Colors.grey.shade700
                      : Colors.grey.shade500,
                ),
              ),
              trailing: const Icon(Icons.edit),
              onTap: _editTargetTabungan,
            ),
          ),
          const SizedBox(height: 16),

          // Daftar tagihan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tagihan Wajib',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              TextButton.icon(
                onPressed: _addTagihan,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_config.tagihanWajib.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 40, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada tagihan.',
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tambahkan tagihan wajib seperti sewa, listrik, atau cicilan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...List.generate(_config.tagihanWajib.length, (i) {
              final t = _config.tagihanWajib[i];
              return Card(
                child: ListTile(
                  leading: Checkbox(
                    value: t.sudahDibayar,
                    onChanged: (val) =>
                        _toggleTagihanDibayar(i, val ?? false),
                    activeColor: Colors.green,
                  ),
                  title: Text(
                    t.nama,
                    style: TextStyle(
                      decoration: t.sudahDibayar
                          ? TextDecoration.lineThrough
                          : null,
                      color: t.sudahDibayar
                          ? Colors.grey.shade400
                          : Colors.grey.shade800,
                    ),
                  ),
                  subtitle: Text(
                    '${formatCurrency.format(t.nominal)}${t.tanggalJatuhTempo != null ? ' • ${dateFormat.format(t.tanggalJatuhTempo!)}' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: t.sudahDibayar
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.edit, size: 18, color: Colors.grey.shade500),
                    onPressed: () => _editTagihan(i),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
