// lib/services/tag_service.dart

import 'package:catat_uang/models/tag_model.dart';
import 'package:catat_uang/services/api_service.dart';

/// Service untuk mengelola tag: CRUD, statistik, dan relasi tag-transaksi.
class TagService {
  /// Ambil semua tag user (dengan statistik transaksi).
  static Future<List<Tag>> getTags() async {
    final response = await ApiService.getTags();
    if (response['success'] == true) {
      final List<dynamic> data = response['data']['data'] ?? [];
      return data.map((json) => Tag.fromJson(json)).toList();
    }
    return [];
  }

  /// Buat tag baru.
  static Future<Tag?> createTag(String nama) async {
    final response = await ApiService.createTag({'nama': nama});
    if (response['success'] == true) {
      return Tag.fromJson(response['data']['data'] ?? response['data']);
    }
    return null;
  }

  /// Update tag (nama, is_pinned).
  static Future<Tag?> updateTag(String id, {String? nama, bool? isPinned}) async {
    final body = <String, dynamic>{};
    if (nama != null) body['nama'] = nama;
    if (isPinned != null) body['is_pinned'] = isPinned;

    final response = await ApiService.updateTag(id, body);
    if (response['success'] == true) {
      return Tag.fromJson(response['data']['data'] ?? response['data']);
    }
    return null;
  }

  /// Hapus tag.
  static Future<bool> deleteTag(String id) async {
    final response = await ApiService.deleteTag(id);
    return response['success'] == true;
  }

  /// Ambil statistik tag.
  static Future<Map<String, dynamic>?> getTagStats(String tagId,
      {String? startDate, String? endDate}) async {
    String endpoint = '/api/tags/$tagId/stats';
    final params = <String>[];
    if (startDate != null) params.add('start_date=$startDate');
    if (endDate != null) params.add('end_date=$endDate');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';

    final response = await ApiService.get(endpoint);
    if (response['success'] == true) {
      return response['data']['data'];
    }
    return null;
  }

  /// Tambah tag ke transaksi (by tag ID atau nama).
  static Future<bool> addTagToTransaction(String transactionId,
      {String? tagId, String? tagNama}) async {
    final body = <String, dynamic>{};
    if (tagId != null) body['tag_id'] = tagId;
    if (tagNama != null) body['tag_nama'] = tagNama;

    final response =
        await ApiService.post('/api/transactions/$transactionId/tags', body: body);
    return response['success'] == true;
  }

  /// Hapus tag dari transaksi.
  static Future<bool> removeTagFromTransaction(
      String transactionId, String tagId) async {
    final response = await ApiService.delete(
        '/api/transactions/$transactionId/tags/$tagId');
    return response['success'] == true;
  }

  /// Parse tag dari teks nota/deskripsi. Cari pola #nama_tag.
  static List<String> parseTagsFromText(String text) {
    final regex = RegExp(r'#(\w+)');
    final matches = regex.allMatches(text);
    return matches.map((m) => m.group(1)!).toList();
  }
}
