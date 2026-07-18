// lib/widgets/book_switcher.dart

import 'package:flutter/material.dart';
import 'package:catat_uang/models/book_model.dart';
import 'package:catat_uang/services/api_service.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// Dropdown di AppBar/header untuk ganti buku aktif.
class BookSwitcher extends StatefulWidget {
  final String? selectedBookId;
  final ValueChanged<String?> onBookChanged;

  const BookSwitcher({
    super.key,
    this.selectedBookId,
    required this.onBookChanged,
  });

  @override
  State<BookSwitcher> createState() => _BookSwitcherState();
}

class _BookSwitcherState extends State<BookSwitcher> {
  List<AccountBook> _books = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    try {
      final response = await ApiService.getBooks();
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        if (mounted) {
          setState(() {
            _books = data.map((json) => AccountBook.fromJson(json)).toList();
            _loading = false;
          });
        }
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'business':
        return Icons.business;
      case 'store':
        return Icons.store;
      case 'home':
        return Icons.home;
      case 'school':
        return Icons.school;
      case 'work':
        return Icons.work;
      default:
        return Icons.book;
    }
  }

  String _getSelectedName() {
    if (widget.selectedBookId == null) return 'Semua Buku';
    final matching = _books.where((b) => b.id == widget.selectedBookId);
    final book = matching.isNotEmpty ? matching.first : null;
    return book?.nama ?? 'Semua Buku';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;

    return PopupMenuButton<String?>(
      onSelected: (value) {
        if (value == '__add_book__') {
          // Navigate to add book screen — caller should handle this separately
          // For now, just don't change selection
          return;
        }
        widget.onBookChanged(value);
      },
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        // Semua Buku
        PopupMenuItem<String?>(
          value: null,
          child: Row(
            children: [
              Icon(Icons.library_books_rounded,
                  size: 20,
                  color: widget.selectedBookId == null
                      ? AppTheme.primaryLight
                      : Colors.grey),
              const SizedBox(width: 12),
              Text(
                'Semua Buku',
                style: TextStyle(
                  fontWeight: widget.selectedBookId == null
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              if (widget.selectedBookId == null) ...[
                const Spacer(),
                Icon(Icons.check, size: 18, color: AppTheme.primaryLight),
              ],
            ],
          ),
        ),
        if (_books.isNotEmpty) const PopupMenuDivider(),
        // List buku
        ..._books.map((book) => PopupMenuItem<String?>(
              value: book.id,
              child: Row(
                children: [
                  Icon(_getIcon(book.icon),
                      size: 20,
                      color: widget.selectedBookId == book.id
                          ? AppTheme.primaryLight
                          : Colors.grey),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      book.nama,
                      style: TextStyle(
                        fontWeight: widget.selectedBookId == book.id
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (book.isDefault)
                    Icon(Icons.star, size: 14, color: Colors.amber.shade600),
                  if (widget.selectedBookId == book.id) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.check, size: 18, color: AppTheme.primaryLight),
                  ],
                ],
              ),
            )),
        const PopupMenuDivider(),
        // Tambah Buku
        const PopupMenuItem<String?>(
          value: '__add_book__',
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, size: 20, color: Colors.blue),
              SizedBox(width: 12),
              Text('Tambah Buku'),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.surfaceDark
              : AppTheme.primaryLight.withAlpha(15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppTheme.dividerDark
                : AppTheme.primaryLight.withAlpha(40),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.book_rounded,
                size: 16, color: AppTheme.primaryLight),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _getSelectedName(),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, size: 18, color: textColor),
          ],
        ),
      ),
    );
  }
}
