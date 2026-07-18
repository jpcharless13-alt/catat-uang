// lib/screens/category_list_screen.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';
import '../models/category_group_model.dart';
import '../services/api_service.dart';
import 'add_edit_category_screen.dart';
import 'category_group_screen.dart';

/// Layar untuk menampilkan daftar kategori transaksi, dikelompokkan per tipe.
class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen>
    with SingleTickerProviderStateMixin {
  List<Category> _categories = [];
  List<CategoryGroup> _groups = [];
  bool _isLoading = true;
  late TabController _tabController;
  String _viewMode = 'type'; // 'type' atau 'group'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCategories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      // Load from API
      final response = await ApiService.getCategories();
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        _categories = data.map((json) => _categoryFromApi(json)).toList();
      }

      // Merge with Hive (local) categories
      try {
        final box = Hive.box<Category>('categories');
        final hiveCategories = box.values.toList();
        final existingIds = _categories.map((c) => c.id).toSet();
        for (final cat in hiveCategories) {
          if (!existingIds.contains(cat.id)) {
            _categories.add(cat);
          }
        }
      } catch (_) {}

      _categories.sort((a, b) => a.namaKategori.compareTo(b.namaKategori));

      // Load groups
      try {
        final groupResponse = await ApiService.getCategoryGroups();
        if (groupResponse['success'] == true) {
          final List<dynamic> groupData = groupResponse['data']['data'] ?? [];
          _groups = groupData.map((json) => CategoryGroup.fromJson(json)).toList();
        }
      } catch (_) {}

      setState(() => _isLoading = false);
    } catch (e) {
      // Fallback to Hive only
      try {
        final box = Hive.box<Category>('categories');
        _categories = box.values.toList();
        _categories.sort((a, b) => a.namaKategori.compareTo(b.namaKategori));
      } catch (_) {}
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Category _categoryFromApi(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      namaKategori: json['nama'] ?? json['nama_kategori'] ?? '',
      tipeDefault: json['tipe'] ?? json['tipe_default'] ?? 'pengeluaran',
      ikon: json['icon'] ?? json['ikon'] ?? 'category',
      isUserDefined: true,
    );
  }

  Map<String, dynamic> _categoryToApi(Category category) {
    return {
      'nama': category.namaKategori,
      'tipe': category.tipeDefault,
      'icon': category.ikon,
    };
  }

  void _navigateToAddEditCategory({Category? category}) async {
    final result = await Navigator.of(context).push<Category>(
      MaterialPageRoute(
        builder: (context) => AddEditCategoryScreen(category: category),
      ),
    );

    if (result != null) {
      try {
        if (category == null) {
          final response = await ApiService.createCategory(_categoryToApi(result));
          // Save to Hive as well (fallback for backend issues)
          try {
            final box = Hive.box<Category>('categories');
            await box.put(result.id, result);
          } catch (_) {}
          if (response['success'] == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Kategori ${result.namaKategori} berhasil ditambahkan.'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          final response =
              await ApiService.updateCategory(category.id, _categoryToApi(result));
          // Update in Hive as well
          try {
            final box = Hive.box<Category>('categories');
            await box.put(result.id, result);
          } catch (_) {}
          if (response['success'] == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Kategori ${result.namaKategori} berhasil diperbarui.'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
        _loadCategories();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _deleteCategory(Category category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arsipkan Kategori'),
        content: Text(
            'Kategori "${category.namaKategori}" akan diarsipkan.\n'
            'Transaksi lama tetap aman, tapi kategori tidak muncul di picker lagi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: const Text('Arsipkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Archive in Hive (soft delete)
      final box = Hive.box<Category>('categories');
      final key = _findCategoryKey(box, category.id);
      if (key != null) {
        await box.put(key, category.copyWith(isArchived: true));
      }

      // Best-effort API delete
      try {
        await ApiService.deleteCategory(category.id);
      } catch (_) {}

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kategori ${category.namaKategori} diarsipkan.'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  dynamic _findCategoryKey(Box<Category> box, String id) {
    for (final k in box.keys) {
      if (box.get(k)?.id == id) return k;
    }
    return null;
  }

  IconData _getIconData(String iconName) {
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
      case 'sports_soccer':
        return Icons.sports_soccer;
      case 'pets':
        return Icons.pets;
      case 'movie':
        return Icons.movie;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'more_horiz':
        return Icons.more_horiz;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Kategori'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: 'Grup Kategori',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const CategoryGroupScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAddEditCategory(),
            tooltip: 'Tambah Kategori Baru',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Per Tipe', icon: Icon(Icons.sort)),
            Tab(text: 'Per Grup', icon: Icon(Icons.folder)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ValueListenableBuilder<Box<Category>>(
              valueListenable: Hive.box<Category>('categories').listenable(),
              builder: (context, box, _) {
                final categories = box.values
                    .where((c) => !c.isArchived)
                    .toList()
                  ..sort((a, b) => a.namaKategori.compareTo(b.namaKategori));
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildByType(categories),
                    _buildByGroup(categories),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditCategory(),
        tooltip: 'Tambah Kategori Baru',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildByType(List<Category> categories) {
    final pemasukan =
        categories.where((c) => c.tipeDefault == 'pemasukan').toList();
    final pengeluaran =
        categories.where((c) => c.tipeDefault == 'pengeluaran').toList();

    if (categories.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada kategori.\nTekan + untuk memulai.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        if (pemasukan.isNotEmpty) ...[
          _sectionHeader('Pemasukan', Colors.green, pemasukan.length),
          ...pemasukan.map((c) => _buildCategoryTile(c)),
        ],
        if (pengeluaran.isNotEmpty) ...[
          _sectionHeader('Pengeluaran', Colors.red, pengeluaran.length),
          ...pengeluaran.map((c) => _buildCategoryTile(c)),
        ],
      ],
    );
  }

  Widget _buildByGroup(List<Category> categories) {
    if (_groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Belum ada grup kategori.\nBuat grup dari tombol di atas.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(8),
      children: _groups.map((group) {
        final catsInGroup =
            categories.where((c) => c.tipeDefault == group.tipe).toList();
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ExpansionTile(
            leading: Icon(
              group.icon == 'folder' ? Icons.folder : Icons.folder_open,
              color: group.tipe == 'pemasukan' ? Colors.green : Colors.red,
            ),
            title: Text(group.nama,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '${catsInGroup.length} kategori',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            children: catsInGroup.isEmpty
                ? [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Belum ada kategori',
                          style: TextStyle(color: Colors.grey)),
                    )
                  ]
                : catsInGroup.map((c) => _buildCategoryTile(c)).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionHeader(String title, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                  fontSize: 12, color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(Category category) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: InkWell(
        onTap: () => _navigateToAddEditCategory(category: category),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(
                _getIconData(category.ikon),
                color: category.tipeDefault == 'pemasukan'
                    ? Colors.green
                    : Colors.red,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.namaKategori,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      category.tipeDefault[0].toUpperCase() +
                          category.tipeDefault.substring(1),
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon:
                    const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                onPressed: () => _deleteCategory(category),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
