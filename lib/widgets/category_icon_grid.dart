// lib/widgets/category_icon_grid.dart

import 'package:flutter/material.dart';
import 'package:catat_uang/models/category_model.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// Grid icon untuk memilih kategori.
/// Alternatif dari dropdown — lebih visual dan cepat.
class CategoryIconGrid extends StatefulWidget {
  final List<Category> categories;
  final String? selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final String?
      filterType; // Filter by type: 'pemasukan', 'pengeluaran', null = semua

  const CategoryIconGrid({
    super.key,
    required this.categories,
    this.selectedCategory,
    required this.onCategorySelected,
    this.filterType,
  });

  @override
  State<CategoryIconGrid> createState() => _CategoryIconGridState();
}

class _CategoryIconGridState extends State<CategoryIconGrid> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Category> get _filteredCategories {
    var cats = widget.categories;
    if (widget.filterType != null) {
      cats = cats.where((c) => c.tipeDefault == widget.filterType).toList();
    }
    if (_searchQuery.isNotEmpty) {
      cats = cats
          .where((c) =>
              c.namaKategori.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    return cats;
  }

  IconData _getCategoryIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'fastfood':
      case 'fast_food':
      case 'makanan':
        return Icons.fastfood_rounded;
      case 'directions_car':
      case 'car':
      case 'transportasi':
        return Icons.directions_car_rounded;
      case 'shopping_bag':
      case 'belanja':
        return Icons.shopping_bag_rounded;
      case 'home':
      case 'rumah':
        return Icons.home_rounded;
      case 'receipt':
      case 'tagihan':
        return Icons.receipt_rounded;
      case 'work':
      case 'pekerjaan':
        return Icons.work_rounded;
      case 'school':
      case 'pendidikan':
        return Icons.school_rounded;
      case 'health':
      case 'kesehatan':
        return Icons.favorite_rounded;
      case 'entertainment':
      case 'hiburan':
        return Icons.movie_rounded;
      case 'phone':
      case 'komunikasi':
        return Icons.phone_android_rounded;
      case 'flight':
      case 'travel':
      case 'perjalanan':
        return Icons.flight_rounded;
      case 'savings':
      case 'tabungan':
        return Icons.savings_rounded;
      case 'gift':
      case 'hadiah':
        return Icons.card_giftcard_rounded;
      case 'pets':
      case 'hewan':
        return Icons.pets_rounded;
      case 'fitness':
      case 'olahraga':
        return Icons.fitness_center_rounded;
      case 'cafe':
      case 'kopi':
        return Icons.local_cafe_rounded;
      case 'clothes':
      case 'pakaian':
        return Icons.checkroom_rounded;
      case 'electricity':
      case 'listrik':
        return Icons.bolt_rounded;
      case 'water':
      case 'air':
        return Icons.water_drop_rounded;
      case 'internet':
      case 'wifi':
        return Icons.wifi_rounded;
      case 'category':
      default:
        return Icons.category_rounded;
    }
  }

  String? _getCategoryIconPath(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'fastfood':
      case 'fast_food':
      case 'makanan':
        return 'assets/coffee/icons/kategori/makanan.png';
      case 'minuman':
      case 'kopi':
      case 'cafe':
        return 'assets/coffee/icons/kategori/kopi-minuman.png';
      case 'bahan_baku':
      case 'bahanbaku':
        return 'assets/coffee/icons/kategori/bahan-baku.png';
      case 'directions_car':
      case 'car':
      case 'transportasi':
        return 'assets/coffee/icons/kategori/transportasi.png';
      case 'nongkrong':
      case 'hangout':
        return 'assets/coffee/icons/kategori/nongkrong.png';
      case 'shopping_bag':
      case 'belanja':
      case 'belanja_online':
        return 'assets/coffee/icons/kategori/belanja-online.png';
      case 'receipt':
      case 'tagihan':
        return 'assets/coffee/icons/kategori/tagihan.png';
      case 'entertainment':
      case 'hiburan':
        return 'assets/coffee/icons/kategori/hiburan.png';
      case 'health':
      case 'kesehatan':
        return 'assets/coffee/icons/kategori/kesehatan.png';
      case 'omzet':
      case 'pemasukan':
      case 'income':
        return 'assets/coffee/icons/kategori/omzet.png';
      default:
        return null;
    }
  }

  Color _getCategoryColor(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'fastfood':
      case 'fast_food':
      case 'makanan':
        return Colors.orange;
      case 'directions_car':
      case 'car':
      case 'transportasi':
        return Colors.blue;
      case 'shopping_bag':
      case 'belanja':
        return Colors.pink;
      case 'home':
      case 'rumah':
        return Colors.brown;
      case 'receipt':
      case 'tagihan':
        return Colors.teal;
      case 'work':
      case 'pekerjaan':
        return Colors.indigo;
      case 'school':
      case 'pendidikan':
        return Colors.purple;
      case 'health':
      case 'kesehatan':
        return Colors.red;
      case 'entertainment':
      case 'hiburan':
        return Colors.amber;
      case 'savings':
      case 'tabungan':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filteredCats = _filteredCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari kategori...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark
                      ? AppTheme.dividerDark
                      : AppTheme.dividerLight,
                ),
              ),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),

        // Grid
        if (filteredCats.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                'Tidak ada kategori ditemukan',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: filteredCats.length,
            itemBuilder: (context, index) {
              final cat = filteredCats[index];
              final isSelected = widget.selectedCategory == cat.namaKategori;
              final iconColor = _getCategoryColor(cat.ikon);

              return GestureDetector(
                onTap: () => widget.onCategorySelected(cat.namaKategori),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? iconColor.withAlpha(isDark ? 60 : 30)
                        : (isDark
                            ? AppTheme.surfaceDark
                            : AppTheme.surfaceLight),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? iconColor
                          : (isDark
                              ? AppTheme.dividerDark
                              : AppTheme.dividerLight),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _getCategoryIconPath(cat.ikon) != null
                          ? Image.asset(
                              _getCategoryIconPath(cat.ikon)!,
                              width: 28,
                              height: 28,
                              errorBuilder: (context, error, stackTrace) => Icon(
                                _getCategoryIcon(cat.ikon),
                                color: iconColor,
                                size: 28,
                              ),
                            )
                          : Icon(
                              _getCategoryIcon(cat.ikon),
                              color: iconColor,
                              size: 28,
                            ),
                      const SizedBox(height: 4),
                      Text(
                        cat.namaKategori,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimaryLight,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
