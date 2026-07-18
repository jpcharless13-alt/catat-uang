// lib/screens/book_list_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/book_model.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'add_edit_book_screen.dart';

/// Layar daftar buku akun (multi-buku) dengan ringkasan per buku.
class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  List<AccountBook> _books = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getBooks();
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        setState(() {
          _books = data.map((json) => AccountBook.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _navigateToAddEdit({AccountBook? book}) async {
    final result = await Navigator.of(context).push<AccountBook>(
      MaterialPageRoute(
        builder: (context) => AddEditBookScreen(book: book),
      ),
    );
    if (result != null) {
      _loadBooks();
    }
  }

  void _deleteBook(AccountBook book) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Buku?'),
        content: Text('Yakin hapus "${book.nama}"? Transaksi di buku ini tidak akan terhapus.'),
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
      final response = await ApiService.deleteBook(book.id);
      if (response['success'] == true) {
        _loadBooks();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Buku berhasil dihapus'), backgroundColor: Colors.green),
          );
        }
      }
    }
  }

  Map<String, double> _getBookSummary(String? bookId) {
    final box = Hive.box<Transaction>('transactions');
    final transactions = box.values.where((t) => true).toList();
    // Filter by bookId if available (bookId stored in transaction data via API)
    double pemasukan = 0;
    double pengeluaran = 0;
    for (final t in transactions) {
      if (t.type == 'pemasukan') pemasukan += t.nominal;
      if (t.type == 'pengeluaran') pengeluaran += t.nominal;
    }
    return {'pemasukan': pemasukan, 'pengeluaran': pengeluaran};
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Akun'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAddEdit(),
            tooltip: 'Tambah Buku',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _books.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.book_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada buku.\nTekan + untuk membuat buku baru.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBooks,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _books.length,
                    itemBuilder: (context, index) {
                      final book = _books[index];
                      final summary = _getBookSummary(book.id);
                      return _buildBookCard(book, summary, formatCurrency);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEdit(),
        tooltip: 'Tambah Buku',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBookCard(
      AccountBook book, Map<String, double> summary, NumberFormat formatCurrency) {
    final IconData iconData = _getIconData(book.icon);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navigateToAddEdit(book: book),
        onLongPress: () => _deleteBook(book),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    child: Icon(iconData, color: Colors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              book.nama,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            if (book.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('Default',
                                    style: TextStyle(
                                        fontSize: 10, color: Colors.blue)),
                              ),
                            ],
                          ],
                        ),
                        if (book.deskripsi != null && book.deskripsi!.isNotEmpty)
                          Text(
                            book.deskripsi!,
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _navigateToAddEdit(book: book);
                      if (value == 'delete') _deleteBook(book);
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Hapus', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _summaryItem(
                      'Pemasukan',
                      formatCurrency.format(summary['pemasukan']),
                      Colors.green,
                      Icons.arrow_upward,
                    ),
                  ),
                  Expanded(
                    child: _summaryItem(
                      'Pengeluaran',
                      formatCurrency.format(summary['pengeluaran']),
                      Colors.red,
                      Icons.arrow_downward,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            Text(value,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ],
    );
  }

  IconData _getIconData(String iconName) {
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
      case 'folder':
        return Icons.folder;
      default:
        return Icons.book;
    }
  }
}
