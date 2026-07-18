// lib/screens/tag_list_screen.dart

import 'package:catat_uang/models/tag_model.dart';
import 'package:catat_uang/screens/tag_stats_screen.dart';
import 'package:catat_uang/services/tag_service.dart';
import 'package:catat_uang/widgets/tag_chip.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';

/// Layar untuk menampilkan daftar tag dan mengelola CRUD-nya.
class TagListScreen extends StatefulWidget {
  const TagListScreen({super.key});

  @override
  State<TagListScreen> createState() => _TagListScreenState();
}

class _TagListScreenState extends State<TagListScreen> {
  late Box<Tag> _tagBox;

  @override
  void initState() {
    super.initState();
    _tagBox = Hive.box<Tag>('tags');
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
              if (tag != null) {
                await _tagBox.put(tag.id, tag);
                if (!mounted) return;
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
              if (updated != null) {
                await _tagBox.put(updated.id, updated);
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
    if (success) {
      final key = _tagBox.keys.firstWhere(
        (k) => _tagBox.get(k)?.id == tag.id,
        orElse: () => null,
      );
      if (key != null) await _tagBox.delete(key);
    }
  }

  void _togglePin(Tag tag) async {
    final updated = await TagService.updateTag(tag.id, isPinned: !tag.isPinned);
    if (updated != null) {
      await _tagBox.put(updated.id, updated);
    }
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
      body: ValueListenableBuilder<Box<Tag>>(
        valueListenable: _tagBox.listenable(),
        builder: (context, box, _) {
          final tags = box.values.toList();

          if (tags.isEmpty) {
            return Center(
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
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: tags.length,
            itemBuilder: (context, index) {
              final tag = tags[index];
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
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateTagDialog,
        tooltip: 'Buat Tag Baru',
        child: const Icon(Icons.add),
      ),
    );
  }
}
