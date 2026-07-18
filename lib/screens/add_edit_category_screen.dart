// lib/screens/add_edit_category_screen.dart

import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/category_group_model.dart';
import '../services/api_service.dart';

/// Layar untuk menambah atau mengedit detail kategori transaksi.
class AddEditCategoryScreen extends StatefulWidget {
  final Category? category;

  const AddEditCategoryScreen({super.key, this.category});

  @override
  State<AddEditCategoryScreen> createState() => _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends State<AddEditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late bool _isEditing;
  late Category _editedCategory;

  final _namaKategoriController = TextEditingController();
  String _selectedTipeDefault = 'pengeluaran';
  String _selectedIconName = 'category';
  String? _selectedGroupId;
  List<CategoryGroup> _groups = [];

  final Map<String, IconData> _iconMap = {
    'category': Icons.category,
    'fastfood': Icons.fastfood,
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'receipt_long': Icons.receipt_long,
    'work': Icons.work,
    'home': Icons.home,
    'shopping_cart': Icons.shopping_cart,
    'shopping_bag': Icons.shopping_bag,
    'health_and_safety': Icons.health_and_safety,
    'school': Icons.school,
    'sports_soccer': Icons.sports_soccer,
    'pets': Icons.pets,
    'movie': Icons.movie,
    'card_giftcard': Icons.card_giftcard,
    'more_horiz': Icons.more_horiz,
    'local_cafe': Icons.local_cafe,
    'volunteer_activism': Icons.volunteer_activism,
    'trending_up': Icons.trending_up,
    'payments': Icons.payments,
    'laptop_mac': Icons.laptop_mac,
    'favorite': Icons.favorite,
    'child_care': Icons.child_care,
    'fitness_center': Icons.fitness_center,
  };

  @override
  void initState() {
    super.initState();
    _isEditing = widget.category != null;
    if (_isEditing) {
      _editedCategory = widget.category!;
      _namaKategoriController.text = _editedCategory.namaKategori;
      _selectedTipeDefault = _editedCategory.tipeDefault;
      _selectedIconName = _editedCategory.ikon;
    } else {
      _editedCategory = Category.empty();
    }
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    try {
      final response = await ApiService.getCategoryGroups();
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        setState(() {
          _groups =
              data.map((json) => CategoryGroup.fromJson(json)).toList();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _namaKategoriController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final newCategory = _editedCategory.copyWith(
      id: _isEditing ? _editedCategory.id : null,
      namaKategori: _namaKategoriController.text.trim(),
      tipeDefault: _selectedTipeDefault,
      ikon: _selectedIconName,
      isUserDefined: true,
    );

    Navigator.of(context).pop(newCategory);
  }

  @override
  Widget build(BuildContext context) {
    // Filter groups by selected tipe
    final filteredGroups =
        _groups.where((g) => g.tipe == _selectedTipeDefault).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Kategori' : 'Tambah Kategori Baru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _submitForm,
            tooltip: 'Simpan Kategori',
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
                  controller: _namaKategoriController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kategori (e.g., Makanan & Minuman)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.label),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama kategori tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedTipeDefault,
                  decoration: const InputDecoration(
                    labelText: 'Tipe Default',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.swap_vert),
                  ),
                  items: <String>[
                    'pemasukan',
                    'pengeluaran',
                    'utang',
                    'piutang'
                  ].map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value[0].toUpperCase() + value.substring(1)),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedTipeDefault = newValue!;
                      _selectedGroupId = null; // Reset group when tipe changes
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Group selector
                if (filteredGroups.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    value: _selectedGroupId,
                    decoration: const InputDecoration(
                      labelText: 'Grup Kategori (opsional)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.folder),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Tanpa Grup',
                            style: TextStyle(color: Colors.grey)),
                      ),
                      ...filteredGroups.map((g) => DropdownMenuItem<String>(
                            value: g.id,
                            child: Row(
                              children: [
                                const Icon(Icons.folder, size: 18),
                                const SizedBox(width: 8),
                                Text(g.nama),
                              ],
                            ),
                          )),
                    ],
                    onChanged: (v) => setState(() => _selectedGroupId = v),
                  ),
                  const SizedBox(height: 16),
                ],
                DropdownButtonFormField<String>(
                  value: _selectedIconName,
                  decoration: InputDecoration(
                    labelText: 'Ikon Kategori',
                    border: const OutlineInputBorder(),
                    prefixIcon: Icon(_iconMap[_selectedIconName] ?? Icons.category),
                  ),
                  items: _iconMap.entries.map<DropdownMenuItem<String>>(
                      (MapEntry<String, IconData> entry) {
                    return DropdownMenuItem<String>(
                      value: entry.key,
                      child: Row(
                        children: [
                          Icon(entry.value),
                          const SizedBox(width: 10),
                          Text(entry.key),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedIconName = newValue!;
                    });
                  },
                ),
                const SizedBox(height: 30),
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Kategori'),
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
