// lib/screens/onboarding/category_onboarding_sheet.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/category_model.dart';

class CategoryOnboardingSheet extends StatefulWidget {
  const CategoryOnboardingSheet({super.key});

  @override
  State<CategoryOnboardingSheet> createState() =>
      _CategoryOnboardingSheetState();
}

class _CategoryOnboardingSheetState extends State<CategoryOnboardingSheet> {
  final Map<String, bool> _suggestedCategories = {
    'Makanan & Minuman': true,
    'Transportasi': true,
    'Belanja': true,
    'Tagihan': true,
    'Hiburan': true,
    'Kesehatan': true,
    'Pendidikan': false,
    'Hadiah & Donasi': false,
    'Keluarga': false,
    'Gaji': true,
  };

  final Map<String, String> _categoryTypes = {
    'Gaji': 'pemasukan',
  };

  final Map<String, String> _categoryIcons = {
    'Makanan & Minuman': 'fastfood',
    'Transportasi': 'directions_car',
    'Belanja': 'shopping_cart',
    'Tagihan': 'receipt_long',
    'Hiburan': 'movie',
    'Kesehatan': 'health_and_safety',
    'Pendidikan': 'school',
    'Hadiah & Donasi': 'card_giftcard',
    'Keluarga': 'home',
    'Gaji': 'work',
  };

  final _customCategoryController = TextEditingController();

  void _saveAndContinue() async {
    final categoryBox = Hive.box<Category>('categories');
    final settingsBox = Hive.box('settings');

    for (var entry in _suggestedCategories.entries) {
      if (entry.value) {
        final newCategory = Category(
          id: const Uuid().v4(),
          userId: 'default_user',
          namaKategori: entry.key,
          tipeDefault: _categoryTypes[entry.key] ?? 'pengeluaran',
          ikon: _categoryIcons[entry.key] ?? 'category',
          isUserDefined: false,
        );
        await categoryBox.put(newCategory.id, newCategory);
      }
    }

    if (_customCategoryController.text.trim().isNotEmpty) {
      final newCategory = Category(
        id: const Uuid().v4(),
        userId: 'default_user',
        namaKategori: _customCategoryController.text.trim(),
        tipeDefault: 'pengeluaran',
        ikon: 'category',
        isUserDefined: true,
      );
      await categoryBox.put(newCategory.id, newCategory);
    }

    await settingsBox.put('hasCompletedCategoryOnboarding', true);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Selamat Datang!',
                style: Theme.of(context).textTheme.headlineMedium),
            const Text(
                'Pilih kategori awal untuk memulai. Anda bisa mengubah ini nanti.'),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _suggestedCategories.keys.map((categoryName) {
                return FilterChip(
                  label: Text(categoryName),
                  selected: _suggestedCategories[categoryName]!,
                  onSelected: (bool selected) {
                    setState(() {
                      _suggestedCategories[categoryName] = selected;
                    });
                  },
                );
              }).toList(),
            ),
            const Divider(height: 30),
            TextField(
              controller: _customCategoryController,
              decoration: const InputDecoration(
                labelText: 'Tambah kategori sendiri (opsional)',
                hintText: 'Contoh: Hobi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveAndContinue,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simpan & Lanjutkan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
