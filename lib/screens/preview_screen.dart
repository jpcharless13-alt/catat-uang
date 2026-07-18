import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import 'transaction_screen.dart';

class PreviewScreen extends StatefulWidget {
  final List<Transaction> draftTransactions;

  const PreviewScreen({super.key, required this.draftTransactions});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late List<Transaction> _localDrafts;

  @override
  void initState() {
    super.initState();
    _localDrafts = List<Transaction>.from(widget.draftTransactions);
  }

  void _editDraft(int index) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            TransactionScreen(transaction: _localDrafts[index]),
      ),
    );

    if (result != null && result is Transaction) {
      setState(() {
        _localDrafts[index] = result;
      });
    }
  }

  void _deleteDraft(int index) {
    setState(() {
      _localDrafts.removeAt(index);
    });
  }

  void _saveAll() {
    Navigator.of(context).pop(_localDrafts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pratinjau Transaksi (${_localDrafts.length})'),
        actions: [
          TextButton(
            onPressed: _localDrafts.isEmpty ? null : _saveAll,
            child: const Text('SIMPAN SEMUA'),
          ),
        ],
      ),
      body: _localDrafts.isEmpty
          ? const Center(child: Text('Tidak ada transaksi yang terdeteksi.'))
          : ListView.builder(
              itemCount: _localDrafts.length,
              itemBuilder: (context, index) {
                final t = _localDrafts[index];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      t.type == 'pemasukan'
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: t.type == 'pemasukan' ? Colors.green : Colors.red,
                    ),
                    title: Text(t.kategori),
                    subtitle: Text(t.deskripsi),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          NumberFormat.currency(
                                  locale: 'id_ID',
                                  symbol: 'Rp ',
                                  decimalDigits: 0)
                              .format(t.nominal),
                          style: TextStyle(
                            color: t.type == 'pemasukan'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _editDraft(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red, size: 20),
                          onPressed: () => _deleteDraft(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _localDrafts.isEmpty ? null : _saveAll,
        icon: const Icon(Icons.check_circle),
        label: const Text('Konfirmasi & Simpan'),
      ),
    );
  }
}
