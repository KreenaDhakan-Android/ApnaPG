import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // Save authentication token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  // Retrieve authentication token
  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // Delete authentication token during logout
  static Future<void> removeToken() async {
    await _storage.delete(key: 'auth_token');
  }
}
