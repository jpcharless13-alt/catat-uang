// lib/services/auth_service.dart

import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

/// Service for authentication: login, register, token management.
class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';

  /// Login and save token.
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final result = await ApiService.login(username, password);
    if (result['success'] == true) {
      final data = result['data'];
      // Handle double-wrapped response: result['data'] may contain another 'data' key
      final innerData = data['data'] is Map ? data['data'] : data;
      final token = (innerData['token'] ?? data['token']) as String?;
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        final userId = innerData['userId'] ?? innerData['user']?['id'] ?? data['userId'];
        if (userId != null) {
          await prefs.setString(_userIdKey, userId.toString());
        }
        final nama = innerData['nama'] ?? innerData['user']?['nama'] ?? data['nama'];
        if (nama != null) {
          await prefs.setString(_userNameKey, nama.toString());
        }
      }
    }
    return result;
  }

  /// Register new user.
  static Future<Map<String, dynamic>> register(
      String username, String password, String nama) async {
    return ApiService.register(username, password, nama);
  }

  /// Logout: clear saved token.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
  }

  /// Check if user is logged in (token exists).
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Get saved token.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Get saved user name.
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }
}
