// lib/screens/category_mapping_screen.dart

import 'package:flutter/material.dart';
import '../models/category_model.dart'; // Import Category model

/// Layar untuk memetakan kategori pengeluaran spesifik ke grup alokasi yang lebih besar.
class CategoryMappingScreen extends StatefulWidget {
  final List<String>
      allExpenseCategories; // Semua kategori pengeluaran yang ada
  final Map<String, String> currentMapping; // Peta kategori saat ini
  final String activePersona; // Persona aktif (untuk menentukan grup default)
  final List<Category> categories; // Daftar kategori dinamis

  const CategoryMappingScreen({
    super.key,
    required this.allExpenseCategories,
    required this.currentMapping,
    required this.activePersona,
    required this.categories, // Categories sekarang wajib
  });

  @override
  State<CategoryMappingScreen> createState() => _CategoryMappingScreenState();
}

class _CategoryMappingScreenState extends State<CategoryMappingScreen> {
  late Map<String, String> _localMapping;
  late List<String> _groups;
  final String _unassignedGroup = 'Belum Dikategorikan';

  @override
  void initState() {
    super.initState();
    _localMapping = Map<String, String>.from(widget.currentMapping);
    _setupGroups();
  }

  /// Menyiapkan daftar grup alokasi berdasarkan persona aktif.
  void _setupGroups() {
    // Ambil grup default berdasarkan persona
    List<String> defaultGroups;
    if (widget.activePersona == 'Bunda') {
      defaultGroups = [
        'Kebutuhan Hidup',
        'Tujuan Masa Depan',
        'Keinginan Keluarga',
        'Kebaikan & Pribadi',
      ];
    } else {
      // Default untuk Gen Z dan Ayah
      defaultGroups = [
        'Kebutuhan',
        'Keinginan',
        'Tujuan Masa Depan',
      ];
    }

    // Tambahkan grup dari kategori yang sudah ada di mapping
    final existingMappedGroups = _localMapping.values.toSet().toList();

    _groups = {...defaultGroups, ...existingMappedGroups, _unassignedGroup}
        .toList();
    _groups.sort(); // Urutkan grup secara alfabetis
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.of(context)
            .pop(_localMapping); // Kirim data terbaru saat kembali
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Peta Kategori'),
          actions: [
            IconButton(
              tooltip: 'Simpan & Kembali',
              icon: const Icon(Icons.check_circle_outline),
              onPressed: () {
                Navigator.of(context).pop(_localMapping);
              },
            ),
          ],
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: widget.allExpenseCategories.length,
          itemBuilder: (context, index) {
            final category = widget.allExpenseCategories[index];
            final currentGroup = _localMapping[category] ?? _unassignedGroup;

            return Card(
              child: ListTile(
                title: Text(category,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: DropdownButton<String>(
                  value: currentGroup,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _localMapping[category] = newValue;
                      });
                    }
                  },
                  items: _groups.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 14)),
                    );
                  }).toList(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
