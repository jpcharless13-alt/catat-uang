// lib/screens/tag_list_screen.dart

import 'package:catat_uang/models/tag_model.dart';
import 'package:catat_uang/screens/tag_stats_screen.dart';
import 'package:catat_uang/services/tag_service.dart';
import 'package:catat_uang/widgets/tag_chip.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Layar untuk menampilkan daftar tag dan mengelola CRUD-nya.
class TagListScreen extends StatefulWidget {
  const TagListScreen({super.key});

  @override
  State<TagListScreen> createState() => _TagListScreenState();
}

class _TagListScreenState extends State<TagListScreen> {
  List<Tag> _tags = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    setState(() => _isLoading = true);
    final tags = await TagService.getTags();
    if (mounted) {
      setState(() {
        _tags = tags;
        _isLoading = false;
      });
    }
  }

  void _showCreateTagDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Tag Baru'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nama Tag',
            hintText: 'contoh: proyek_a',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.none,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              final nama = controller.text.trim();
              if (nama.isEmpty) return;
              Navigator.of(ctx).pop();
              final tag = await TagService.createTag(nama);
              if (tag != null && mounted) {
                _loadTags();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Tag "$nama" berhasil dibuat.'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gagal membuat tag. Mungkin sudah ada.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  void _showEditTagDialog(Tag tag) {
    final controller = TextEditingController(text: tag.nama);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Tag'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nama Tag',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              final nama = controller.text.trim();
              if (nama.isEmpty) return;
              Navigator.of(ctx).pop();
              final updated = await TagService.updateTag(tag.id, nama: nama);
              if (updated != null && mounted) {
                _loadTags();
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _deleteTag(Tag tag) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tag'),
        content: Text(
            'Yakin ingin menghapus tag "${tag.nama}"?\nTag akan dihapus dari semua transaksi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await TagService.deleteTag(tag.id);
    if (success && mounted) {
      _loadTags();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tag "${tag.nama}" berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _togglePin(Tag tag) async {
    await TagService.updateTag(tag.id, isPinned: !tag.isPinned);
    _loadTags();
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tag'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateTagDialog,
            tooltip: 'Buat Tag Baru',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tags.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.label_off,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada tag.\nTekan tombol + untuk membuat tag.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gunakan #nota saat input transaksi\nuntuk otomatis membuat tag.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadTags,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _tags.length,
                    itemBuilder: (context, index) {
                      final tag = _tags[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 4),
                        child: ListTile(
                          leading: TagChip(
                            tagName: tag.nama,
                            compact: true,
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tag.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              if (tag.isPinned)
                                Icon(Icons.push_pin,
                                    size: 16,
                                    color: Theme.of(context).primaryColor),
                            ],
                          ),
                          subtitle: Text(
                            '${tag.transactionCount} transaksi • ${formatCurrency.format(tag.totalNominal)}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              switch (value) {
                                case 'pin':
                                  _togglePin(tag);
                                  break;
                                case 'edit':
                                  _showEditTagDialog(tag);
                                  break;
                                case 'delete':
                                  _deleteTag(tag);
                                  break;
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'pin',
                                child: Row(
                                  children: [
                                    Icon(
                                      tag.isPinned
                                          ? Icons.push_pin_outlined
                                          : Icons.push_pin,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(tag.isPinned ? 'Unpin' : 'Pin'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 18),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete,
                                        size: 18, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Hapus',
                                        style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    TagStatsScreen(tag: tag),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateTagDialog,
        tooltip: 'Buat Tag Baru',
        child: const Icon(Icons.add),
      ),
    );
  }
}
