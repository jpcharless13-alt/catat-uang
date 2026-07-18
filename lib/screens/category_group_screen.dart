// lib/screens/category_group_screen.dart

import 'package:flutter/material.dart';
import '../models/category_group_model.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'add_edit_category_screen.dart';

/// Layar daftar grup kategori dengan kategori di dalamnya.
class CategoryGroupScreen extends StatefulWidget {
  const CategoryGroupScreen({super.key});

  @override
  State<CategoryGroupScreen> createState() => _CategoryGroupScreenState();
}

class _CategoryGroupScreenState extends State<CategoryGroupScreen> {
  List<CategoryGroup> _groups = [];
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final groupResponse = await ApiService.getCategoryGroups();
      final catResponse = await ApiService.getCategories();

      if (groupResponse['success'] == true) {
        final List<dynamic> data = groupResponse['data']['data'] ?? [];
        _groups = data.map((json) => CategoryGroup.fromJson(json)).toList();
      }
      if (catResponse['success'] == true) {
        final List<dynamic> data = catResponse['data']['data'] ?? [];
        _categories =
            data.map((json) => _categoryFromApi(json)).toList();
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  Category _categoryFromApi(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? 'default_user',
      namaKategori: json['nama_kategori'] ?? json['namaKategori'] ?? '',
      tipeDefault: json['tipe_default'] ?? json['tipeDefault'] ?? 'pengeluaran',
      ikon: json['ikon'] ?? 'category',
      isUserDefined: json['is_user_defined'] ?? json['isUserDefined'] ?? true,
    );
  }

  void _showAddGroupDialog() {
    final namaController = TextEditingController();
    String tipe = 'pengeluaran';
    String icon = 'folder';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Grup Kategori'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Grup',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: tipe,
                decoration: const InputDecoration(
                  labelText: 'Tipe',
                  border: OutlineInputBorder(),
                ),
                items: ['pemasukan', 'pengeluaran']
                    .map((v) => DropdownMenuItem(
                          value: v,
                          child: Text(v[0].toUpperCase() + v.substring(1)),
                        ))
                    .toList(),
                onChanged: (v) => setDialogState(() => tipe = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (namaController.text.trim().isEmpty) return;
                final response = await ApiService.createCategoryGroup({
                  'nama': namaController.text.trim(),
                  'tipe': tipe,
                  'icon': icon,
                });
                if (response['success'] == true) {
                  Navigator.pop(ctx);
                  _loadData();
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteGroup(CategoryGroup group) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Grup?'),
        content: Text('Yakin hapus "${group.nama}"? Kategori di dalamnya tidak terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ApiService.deleteCategoryGroup(group.id);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grup Kategori'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddGroupDialog,
            tooltip: 'Tambah Grup',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // Grup-grup
                  ..._groups.map((group) {
                    final catsInGroup = _categories
                        .where((c) => c.tipeDefault == group.tipe)
                        .toList();
                    return _buildGroupCard(group, catsInGroup);
                  }),
                  // Kategori tanpa grup
                  if (_categories.where((c) => !_groups.any((g) => g.tipe == c.tipeDefault)).isNotEmpty)
                    _buildUngroupedCard(),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddGroupDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildGroupCard(CategoryGroup group, List<Category> cats) {
    final IconData iconData = _getIconData(group.icon);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: group.tipe == 'pemasukan'
              ? Colors.green.shade50
              : Colors.red.shade50,
          child: Icon(iconData,
              color: group.tipe == 'pemasukan' ? Colors.green : Colors.red),
        ),
        title: Text(group.nama,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${group.tipe[0].toUpperCase() + group.tipe.substring(1)} • ${cats.length} kategori',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'delete') _deleteGroup(group);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'delete',
              child: Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
        children: cats.isEmpty
            ? [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada kategori di grup ini',
                      style: TextStyle(color: Colors.grey)),
                )
              ]
            : cats
                .map((cat) => ListTile(
                      leading: Icon(_getCatIcon(cat.ikon), size: 20),
                      title: Text(cat.namaKategori),
                      dense: true,
                    ))
                .toList(),
      ),
    );
  }

  Widget _buildUngroupedCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Kategori lainnya bisa dikelompokkan dari sini.',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'home':
        return Icons.home;
      case 'health_and_safety':
        return Icons.health_and_safety;
      case 'school':
        return Icons.school;
      case 'movie':
        return Icons.movie;
      case 'work':
        return Icons.work;
      default:
        return Icons.folder;
    }
  }

  IconData _getCatIcon(String iconName) {
    switch (iconName) {
      case 'fastfood':
        return Icons.fastfood;
      case 'directions_car':
        return Icons.directions_car;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'work':
        return Icons.work;
      case 'home':
        return Icons.home;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'health_and_safety':
        return Icons.health_and_safety;
      case 'school':
        return Icons.school;
      case 'movie':
        return Icons.movie;
      default:
        return Icons.category;
    }
  }
}
