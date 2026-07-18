// lib/services/export_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction_model.dart';
import 'api_service.dart';

/// Service untuk export transaksi ke CSV.
class ExportService {
  /// Export transaksi ke CSV dari API response.
  static Future<File> exportTransactionsToCsv({
    DateTime? from,
    DateTime? to,
    String? kategori,
    String? tipe,
    String? bookId,
  }) async {
    // Fetch data dari API
    final response = await ApiService.exportCsv(
      from: from != null ? DateFormat('yyyy-MM-dd').format(from) : null,
      to: to != null ? DateFormat('yyyy-MM-dd').format(to) : null,
      kategori: kategori,
      tipe: tipe,
      bookId: bookId,
    );

    List<dynamic> transactions = [];
    if (response['success'] == true) {
      transactions = response['data']['data'] ?? [];
    }

    return _generateCsv(transactions);
  }

  /// Generate CSV dari list transaksi (offline/local).
  static Future<File> exportLocalTransactionsToCsv(
    List<Transaction> transactions, {
    DateTime? from,
    DateTime? to,
    String? kategori,
    String? tipe,
  }) async {
    // Filter
    var filtered = transactions.toList();
    if (from != null) {
      filtered = filtered.where((t) => t.timestamp.isAfter(from)).toList();
    }
    if (to != null) {
      filtered = filtered
          .where((t) => t.timestamp.isBefore(to.add(const Duration(days: 1))))
          .toList();
    }
    if (kategori != null && kategori.isNotEmpty) {
      filtered = filtered.where((t) => t.kategori == kategori).toList();
    }
    if (tipe != null && tipe.isNotEmpty) {
      filtered = filtered.where((t) => t.type == tipe).toList();
    }

    // Sort by date
    filtered.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Convert to map list
    final data = filtered
        .map((t) => {
              'timestamp': t.timestamp.toIso8601String(),
              'type': t.type,
              'kategori': t.kategori,
              'nominal': t.nominal,
              'deskripsi': t.deskripsi,
            })
        .toList();

    return _generateCsv(data);
  }

  static Future<File> _generateCsv(List<dynamic> transactions) async {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    // Header
    List<List<dynamic>> csvData = [
      ['Tanggal', 'Tipe', 'Kategori', 'Nominal', 'Deskripsi'],
    ];

    // Rows
    for (final t in transactions) {
      String tanggal;
      String tipe;
      String kategori;
      double nominal;
      String deskripsi;

      if (t is Map) {
        tanggal = t['timestamp'] != null
            ? dateFormat.format(DateTime.parse(t['timestamp']))
            : '';
        tipe = t['type']?.toString() ?? '';
        kategori = t['kategori']?.toString() ?? '';
        nominal = (t['nominal'] as num?)?.toDouble() ?? 0;
        deskripsi = t['deskripsi']?.toString() ?? '';
      } else {
        continue;
      }

      csvData.add([tanggal, tipe, kategori, nominal, deskripsi]);
    }

    // Convert to CSV string
    final csvString = const ListToCsvConverter().convert(csvData);

    // Save to file
    final directory = await getTemporaryDirectory();
    final now = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${directory.path}/catat_uang_export_$now.csv');
    await file.writeAsString(csvString, encoding: utf8);

    return file;
  }

  /// Share CSV file using share_plus.
  static Future<void> shareCsvFile(File file) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Export Catat Uang',
      subject: 'Data Transaksi Catat Uang',
    );
  }

  /// Preview transaksi sebelum export.
  static List<Map<String, dynamic>> previewTransactions(
    List<Transaction> transactions, {
    DateTime? from,
    DateTime? to,
    String? kategori,
    String? tipe,
  }) {
    var filtered = transactions.toList();
    if (from != null) {
      filtered = filtered.where((t) => t.timestamp.isAfter(from)).toList();
    }
    if (to != null) {
      filtered = filtered
          .where((t) => t.timestamp.isBefore(to.add(const Duration(days: 1))))
          .toList();
    }
    if (kategori != null && kategori.isNotEmpty) {
      filtered = filtered.where((t) => t.kategori == kategori).toList();
    }
    if (tipe != null && tipe.isNotEmpty) {
      filtered = filtered.where((t) => t.type == tipe).toList();
    }

    filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return filtered
        .map((t) => {
              'id': t.id,
              'tanggal': t.timestamp,
              'type': t.type,
              'kategori': t.kategori,
              'nominal': t.nominal,
              'deskripsi': t.deskripsi,
            })
        .toList();
  }
}
