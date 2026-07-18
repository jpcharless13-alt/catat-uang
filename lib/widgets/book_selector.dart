// lib/widgets/book_selector.dart

import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../services/api_service.dart';

/// Widget dropdown untuk memilih buku akun.
/// Digunakan di form transaksi, budget, dll.
class BookSelector extends StatefulWidget {
  final String? selectedBookId;
  final ValueChanged<String?> onChanged;
  final bool showLabel;

  const BookSelector({
    super.key,
    this.selectedBookId,
    required this.onChanged,
    this.showLabel = true,
  });

  @override
  State<BookSelector> createState() => _BookSelectorState();
}

class _BookSelectorState extends State<BookSelector> {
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
        setState(() {
          _books = data.map((json) => AccountBook.fromJson(json)).toList();
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      setState(() => _loading = false);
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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 48,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_books.isEmpty) {
      return const SizedBox.shrink();
    }

    // Pastikan selectedBookId valid
    String? validSelection = widget.selectedBookId;
    if (validSelection != null &&
        !_books.any((b) => b.id == validSelection)) {
      validSelection = null;
    }

    return DropdownButtonFormField<String>(
      value: validSelection,
      decoration: InputDecoration(
        labelText: widget.showLabel ? 'Buku' : null,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.book),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        const DropdownMenuItem<String>(
          value: null,
          child: Text('Semua Buku', style: TextStyle(color: Colors.grey)),
        ),
        ..._books.map((book) => DropdownMenuItem<String>(
              value: book.id,
              child: Row(
                children: [
                  Icon(_getIcon(book.icon), size: 18, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(book.nama),
                  if (book.isDefault) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                  ],
                ],
              ),
            )),
      ],
      onChanged: widget.onChanged,
    );
  }
}
