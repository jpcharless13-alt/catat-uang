// lib/services/backup_service.dart

import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'api_service.dart';

/// Service untuk backup dan restore data aplikasi ke server.
class BackupService {
  /// Export semua data lokal ke JSON Map.
  static Map<String, dynamic> exportAllData() {
    final transactionsBox = Hive.box('transactions');
    final accountsBox = Hive.box('accounts');
    final categoriesBox = Hive.box('categories');
    final budgetsBox = Hive.box('budgets');
    final goalsBox = Hive.box('goals');
    final debtLoansBox = Hive.box('debt_loans');
    final recurringBox = Hive.box('recurring_transactions');
    final settingsBox = Hive.box('settings');
    final tagsBox = Hive.box('tags')..isOpen;
    final booksBox = Hive.box('account_books');
    final categoryGroupsBox = Hive.box('category_groups');
    final wishlistsBox = Hive.box('wishlists');
    final goalRecordsBox = Hive.box('goal_records');

    return {
      'version': '1.0',
      'created_at': DateTime.now().toIso8601String(),
      'transactions': _boxToList(transactionsBox),
      'accounts': _boxToList(accountsBox),
      'categories': _boxToList(categoriesBox),
      'budgets': _boxToList(budgetsBox),
      'goals': _boxToList(goalsBox),
      'debt_loans': _boxToList(debtLoansBox),
      'recurring_transactions': _boxToList(recurringBox),
      'settings': _boxToMap(settingsBox),
      'tags': _boxToList(tagsBox),
      'account_books': _boxToList(booksBox),
      'category_groups': _boxToList(categoryGroupsBox),
      'wishlists': _boxToList(wishlistsBox),
      'goal_records': _boxToList(goalRecordsBox),
    };
  }

  /// Convert backup data ke JSON string.
  static String exportToJson() {
    final data = exportAllData();
    return json.encode(data);
  }

  /// Upload backup ke server.
  static Future<Map<String, dynamic>> uploadBackup() async {
    final jsonStr = exportToJson();
    final result = await ApiService.post('/api/backup/upload', body: {
      'data': jsonStr,
      'created_at': DateTime.now().toIso8601String(),
      'size_bytes': utf8.encode(jsonStr).length,
    });
    return result;
  }

  /// Download backup terakhir dari server.
  static Future<Map<String, dynamic>> downloadLatestBackup() async {
    return ApiService.get('/api/backup/download');
  }

  /// List semua backup di server.
  static Future<Map<String, dynamic>> listBackups() async {
    return ApiService.get('/api/backup/list');
  }

  /// Restore data dari JSON string ke Hive boxes.
  /// Return jumlah item yang di-restore per box.
  /// Validates JSON structure before restoring.
  static Future<Map<String, int>> restoreFromJson(String jsonStr) async {
    final data = json.decode(jsonStr) as Map<String, dynamic>;
    
    // Validate: must have at least one known box key
    const knownKeys = [
      'transactions', 'accounts', 'categories', 'budgets',
      'goals', 'debt_loans', 'tags', 'wishlists',
    ];
    final hasValidKey = knownKeys.any((k) => data.containsKey(k) && data[k] is List);
    if (!hasValidKey) {
      throw Exception('File backup tidak valid: tidak ditemukan data yang dikenal.');
    }
    
    final result = <String, int>{};

    result['transactions'] = await _restoreBox('transactions', data['transactions']);
    result['accounts'] = await _restoreBox('accounts', data['accounts']);
    result['categories'] = await _restoreBox('categories', data['categories']);
    result['budgets'] = await _restoreBox('budgets', data['budgets']);
    result['goals'] = await _restoreBox('goals', data['goals']);
    result['debt_loans'] = await _restoreBox('debt_loans', data['debt_loans']);
    result['recurring_transactions'] = await _restoreBox('recurring_transactions', data['recurring_transactions']);
    result['tags'] = await _restoreBox('tags', data['tags']);
    result['account_books'] = await _restoreBox('account_books', data['account_books']);
    result['category_groups'] = await _restoreBox('category_groups', data['category_groups']);
    result['wishlists'] = await _restoreBox('wishlists', data['wishlists']);
    result['goal_records'] = await _restoreBox('goal_records', data['goal_records']);

    // Restore settings
    if (data['settings'] != null) {
      final settingsBox = Hive.box('settings');
      final settingsMap = data['settings'] as Map<String, dynamic>;
      for (final entry in settingsMap.entries) {
        await settingsBox.put(entry.key, entry.value);
      }
      result['settings'] = settingsMap.length;
    }

    return result;
  }

  /// Restore dari server (download + restore).
  static Future<Map<String, int>> restoreFromServer() async {
    final response = await downloadLatestBackup();
    if (response['success'] != true) {
      throw Exception(response['error'] ?? 'Gagal download backup');
    }
    final backupData = response['data'];
    final jsonStr = backupData is String ? backupData : json.encode(backupData['data'] ?? backupData);
    return restoreFromJson(jsonStr);
  }

  /// Hitung jumlah total transaksi di backup.
  static int countTransactions(String jsonStr) {
    try {
      final data = json.decode(jsonStr) as Map<String, dynamic>;
      final transactions = data['transactions'] as List?;
      return transactions?.length ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Hitung ukuran backup dalam bytes.
  static int getBackupSizeBytes(String jsonStr) {
    return utf8.encode(jsonStr).length;
  }

  /// Format ukuran file ke string human-readable.
  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // --- Helpers ---

  static List<Map<String, dynamic>> _boxToList(Box box) {
    return box.values.map((item) {
      if (item is Map) return Map<String, dynamic>.from(item);
      // Hive object — coba convert ke map via toJson jika ada
      try {
        return Map<String, dynamic>.from(
          json.decode(json.encode(item, toEncodable: (o) => o.toString()))
              as Map,
        );
      } catch (_) {
        return {'_raw': item.toString()};
      }
    }).toList();
  }

  static Map<String, dynamic> _boxToMap(Box box) {
    final result = <String, dynamic>{};
    for (final key in box.keys) {
      result[key.toString()] = box.get(key);
    }
    return result;
  }

  static Future<int> _restoreBox(String boxName, dynamic data) async {
    if (data == null || data is! List) return 0;
    try {
      final box = Hive.box(boxName);
      await box.clear();
      int count = 0;
      for (final item in data) {
        if (item is Map) {
          final id = item['id'] ?? item['_id'] ?? count.toString();
          await box.put(id, item);
          count++;
        }
      }
      return count;
    } catch (_) {
      return 0;
    }
  }
}
