import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_config.dart';
import 'auth_storage.dart';

class ApiService {
  // Test connection with PHP backend
  static Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConfig.baseUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API connection failed: $e');
    }
  }

  // Register a new owner
  static Future<Map<String, dynamic>> registerOwner({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.registerOwner),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'name': name,
              'email': email,
              'phone': phone,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> result =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result['success'] == true) {
        return result;
      }

      throw Exception(result['message'] ?? 'Registration failed');
    } catch (e) {
      if (e is FormatException) {
        throw Exception('Invalid response received from server');
      }
      rethrow;
    }
  }

  // Login user
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse(ApiConfig.login),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      )
          .timeout(const Duration(seconds: 15));

      // Check the server response
      print('LOGIN STATUS CODE: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Login failed');
    } on FormatException {
      throw Exception(
        'PHP server did not return valid JSON. Check the debug console.',
      );
    } catch (e) {
      rethrow;
    }
  }


  // Verify owner email using OTP
  static Future<Map<String, dynamic>> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse(ApiConfig.verifyEmailOtp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'otp': otp,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(
        decoded['message'] ?? 'Email verification failed',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Resend email verification OTP
  static Future<Map<String, dynamic>> resendEmailOtp({
    required String email,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse(ApiConfig.resendEmailOtp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(
        decoded['message'] ?? 'Unable to resend OTP',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await AuthStorage.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // Get all PGs belonging to the logged-in owner
  static Future<Map<String, dynamic>> getAllPGs() async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .get(
        Uri.parse('${ApiConfig.baseUrl}pg/get_all_pgs.php'),
        headers: headers,
      )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Unable to fetch PGs');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }
}
