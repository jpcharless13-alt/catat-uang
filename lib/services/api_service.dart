// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

/// Centralized API service for all backend HTTP calls.
class ApiService {
  static const String _defaultBaseUrl = 'http://51.79.145.27';
  static String _baseUrl = _defaultBaseUrl;

  static void setBaseUrl(String url) {
    _baseUrl = url;
  }

  static String get baseUrl => _baseUrl;

  // --- Headers ---

  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- Generic HTTP helpers ---

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final body = json.decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return {'success': true, 'data': body};
    }
    return {
      'success': false,
      'error': body['message'] ?? body['error'] ?? 'Unknown error',
      'statusCode': response.statusCode,
    };
  }

  static Future<Map<String, dynamic>> get(String endpoint) async {
    final headers = await _headers();
    final response = await http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> post(String endpoint,
      {Map<String, dynamic>? body}) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$_baseUrl$endpoint'),
      headers: headers,
      body: body != null ? json.encode(body) : null,
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> put(String endpoint,
      {Map<String, dynamic>? body}) async {
    final headers = await _headers();
    final response = await http.put(
      Uri.parse('$_baseUrl$endpoint'),
      headers: headers,
      body: body != null ? json.encode(body) : null,
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> delete(String endpoint) async {
    final headers = await _headers();
    final response = await http.delete(
      Uri.parse('$_baseUrl$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  // --- Auth ---

  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    return post('/api/auth/login', body: {
      'username': username,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> register(
      String username, String password, String nama) async {
    return post('/api/auth/register', body: {
      'username': username,
      'password': password,
      'nama': nama,
    });
  }

  // --- Accounts ---

  static Future<Map<String, dynamic>> getAccounts() => get('/api/accounts');

  static Future<Map<String, dynamic>> createAccount(
          Map<String, dynamic> data) =>
      post('/api/accounts', body: data);

  static Future<Map<String, dynamic>> updateAccount(
          String id, Map<String, dynamic> data) =>
      put('/api/accounts/$id', body: data);

  static Future<Map<String, dynamic>> deleteAccount(String id) =>
      delete('/api/accounts/$id');

  static Future<Map<String, dynamic>> getAccountChanges(String accountId) =>
      get('/api/accounts/$accountId/changes');

  // --- Transactions ---

  static Future<Map<String, dynamic>> getTransactions() =>
      get('/api/transactions');

  static Future<Map<String, dynamic>> createTransaction(
          Map<String, dynamic> data) =>
      post('/api/transactions', body: data);

  static Future<Map<String, dynamic>> updateTransaction(
          String id, Map<String, dynamic> data) =>
      put('/api/transactions/$id', body: data);

  static Future<Map<String, dynamic>> deleteTransaction(String id) =>
      delete('/api/transactions/$id');

  static Future<Map<String, dynamic>> duplicateTransaction(String id) =>
      post('/api/transactions/$id/duplicate');

  static Future<Map<String, dynamic>> bulkDeleteTransactions(
          List<String> ids) =>
      post('/api/transactions/bulk-delete', body: {'ids': ids});

  // --- Budgets ---

  static Future<Map<String, dynamic>> getBudgets() => get('/api/budgets');

  static Future<Map<String, dynamic>> createBudget(
          Map<String, dynamic> data) =>
      post('/api/budgets', body: data);

  static Future<Map<String, dynamic>> updateBudget(
          String id, Map<String, dynamic> data) =>
      put('/api/budgets/$id', body: data);

  static Future<Map<String, dynamic>> deleteBudget(String id) =>
      delete('/api/budgets/$id');

  // --- Goals ---

  static Future<Map<String, dynamic>> getGoals() => get('/api/goals');

  static Future<Map<String, dynamic>> createGoal(
          Map<String, dynamic> data) =>
      post('/api/goals', body: data);

  static Future<Map<String, dynamic>> updateGoal(
          String id, Map<String, dynamic> data) =>
      put('/api/goals/$id', body: data);

  static Future<Map<String, dynamic>> deleteGoal(String id) =>
      delete('/api/goals/$id');

  // --- Debt/Loans ---

  static Future<Map<String, dynamic>> getDebtLoans() => get('/api/debt-loans');

  static Future<Map<String, dynamic>> createDebtLoan(
          Map<String, dynamic> data) =>
      post('/api/debt-loans', body: data);

  static Future<Map<String, dynamic>> updateDebtLoan(
          String id, Map<String, dynamic> data) =>
      put('/api/debt-loans/$id', body: data);

  static Future<Map<String, dynamic>> deleteDebtLoan(String id) =>
      delete('/api/debt-loans/$id');

  // --- Saldo Aman ---

  static Future<Map<String, dynamic>> getSaldoAman() => get('/api/saldo-aman');

  static Future<Map<String, dynamic>> updateSaldoAman(
          Map<String, dynamic> data) =>
      put('/api/saldo-aman', body: data);

  static Future<Map<String, dynamic>> cekSaldoAman(double nominal) =>
      get('/api/saldo-aman/cek/$nominal');

  // --- Tagihan ---

  static Future<Map<String, dynamic>> getTagihan() => get('/api/tagihan');

  static Future<Map<String, dynamic>> createTagihan(
          Map<String, dynamic> data) =>
      post('/api/tagihan', body: data);

  static Future<Map<String, dynamic>> updateTagihan(
          String id, Map<String, dynamic> data) =>
      put('/api/tagihan/$id', body: data);

  static Future<Map<String, dynamic>> deleteTagihan(String id) =>
      delete('/api/tagihan/$id');

  // --- Categories ---

  static Future<Map<String, dynamic>> getCategories() =>
      get('/api/categories');

  static Future<Map<String, dynamic>> createCategory(
          Map<String, dynamic> data) =>
      post('/api/categories', body: data);

  static Future<Map<String, dynamic>> updateCategory(
          String id, Map<String, dynamic> data) =>
      put('/api/categories/$id', body: data);

  static Future<Map<String, dynamic>> deleteCategory(String id) =>
      delete('/api/categories/$id');

  // --- Members ---

  static Future<Map<String, dynamic>> getMembers() => get('/api/members');

  static Future<Map<String, dynamic>> createMember(
          Map<String, dynamic> data) =>
      post('/api/members', body: data);

  static Future<Map<String, dynamic>> updateMember(
          String id, Map<String, dynamic> data) =>
      put('/api/members/$id', body: data);

  static Future<Map<String, dynamic>> deleteMember(String id) =>
      delete('/api/members/$id');

  // --- Tags ---

  static Future<Map<String, dynamic>> getTags() => get('/api/tags');

  static Future<Map<String, dynamic>> createTag(Map<String, dynamic> data) =>
      post('/api/tags', body: data);

  static Future<Map<String, dynamic>> updateTag(
          String id, Map<String, dynamic> data) =>
      put('/api/tags/$id', body: data);

  static Future<Map<String, dynamic>> deleteTag(String id) =>
      delete('/api/tags/$id');

  static Future<Map<String, dynamic>> getTagStats(String id) =>
      get('/api/tags/$id/stats');

  static Future<Map<String, dynamic>> addTagToTransaction(
          String transactionId, Map<String, dynamic> data) =>
      post('/api/transactions/$transactionId/tags', body: data);

  static Future<Map<String, dynamic>> removeTagFromTransaction(
          String transactionId, String tagId) =>
      delete('/api/transactions/$transactionId/tags/$tagId');

  // --- Dashboard ---

  static Future<Map<String, dynamic>> getDashboardSummary() =>
      get('/api/dashboard/summary');

  // --- Persona ---

  static Future<Map<String, dynamic>> getPersona() => get('/api/persona');

  static Future<Map<String, dynamic>> updatePersona(String personaType) =>
      put('/api/persona', body: {'persona_type': personaType});

  // --- AI Insight ---

  static Future<Map<String, dynamic>> getInsightHarian() =>
      get('/api/insight/harian');

  static Future<Map<String, dynamic>> refreshInsight() =>
      post('/api/insight/refresh');

  // --- Notification Preview ---

  static Future<Map<String, dynamic>> getNotificationPreview() =>
      get('/api/notifications/preview');

  // --- Health ---

  static Future<Map<String, dynamic>> healthCheck() => get('/health');

  // --- Books (Multi-Buku) ---

  static Future<Map<String, dynamic>> getBooks() => get('/api/books');

  static Future<Map<String, dynamic>> createBook(
          Map<String, dynamic> data) =>
      post('/api/books', body: data);

  static Future<Map<String, dynamic>> updateBook(
          String id, Map<String, dynamic> data) =>
      put('/api/books/$id', body: data);

  static Future<Map<String, dynamic>> deleteBook(String id) =>
      delete('/api/books/$id');

  static Future<Map<String, dynamic>> getBookSummary(String id) =>
      get('/api/books/$id/summary');

  // --- Category Groups ---

  static Future<Map<String, dynamic>> getCategoryGroups() =>
      get('/api/category-groups');

  static Future<Map<String, dynamic>> createCategoryGroup(
          Map<String, dynamic> data) =>
      post('/api/category-groups', body: data);

  static Future<Map<String, dynamic>> updateCategoryGroup(
          String id, Map<String, dynamic> data) =>
      put('/api/category-groups/$id', body: data);

  static Future<Map<String, dynamic>> deleteCategoryGroup(String id) =>
      delete('/api/category-groups/$id');

  // --- Wishlist ---

  static Future<Map<String, dynamic>> getWishlist() => get('/api/wishlist');

  static Future<Map<String, dynamic>> createWishlist(
          Map<String, dynamic> data) =>
      post('/api/wishlist', body: data);

  static Future<Map<String, dynamic>> updateWishlist(
          String id, Map<String, dynamic> data) =>
      put('/api/wishlist/$id', body: data);

  static Future<Map<String, dynamic>> deleteWishlist(String id) =>
      delete('/api/wishlist/$id');

  static Future<Map<String, dynamic>> markWishlistBought(String id) =>
      put('/api/wishlist/$id/bought');

  // --- Goal Records ---

  static Future<Map<String, dynamic>> getGoalRecords(String goalId) =>
      get('/api/goals/$goalId/records');

  static Future<Map<String, dynamic>> createGoalRecord(
          String goalId, Map<String, dynamic> data) =>
      post('/api/goals/$goalId/records', body: data);

  // --- Export ---

  static Future<Map<String, dynamic>> exportCsv({String? from, String? to,
      String? kategori, String? tipe, String? bookId}) {
    final params = <String>[];
    if (from != null) params.add('from=$from');
    if (to != null) params.add('to=$to');
    if (kategori != null) params.add('kategori=$kategori');
    if (tipe != null) params.add('tipe=$tipe');
    if (bookId != null) params.add('book_id=$bookId');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    return get('/api/export/csv$query');
  }

  // --- Transactions with book filter ---

  static Future<Map<String, dynamic>> getTransactionsByBook(String? bookId) {
    if (bookId == null) return getTransactions();
    return get('/api/transactions?book_id=$bookId');
  }

  // --- Backup ---

  static Future<Map<String, dynamic>> uploadBackup(Map<String, dynamic> data) =>
      post('/api/backup/upload', body: data);

  static Future<Map<String, dynamic>> downloadLatestBackup() =>
      get('/api/backup/download');

  static Future<Map<String, dynamic>> listBackups() =>
      get('/api/backup/list');

  static Future<Map<String, dynamic>> deleteBackup(String id) =>
      delete('/api/backup/$id');
}
