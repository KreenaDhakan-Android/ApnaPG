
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

      print('LOGIN STATUS CODE: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        final data = decoded['data'];

        if (data is! Map<String, dynamic>) {
          throw Exception('Invalid login response data');
        }

        final token = data['token'];

        if (token == null || token.toString().isEmpty) {
          throw Exception('Authentication token not received');
        }

        // Save authentication token
        await AuthStorage.saveToken(token.toString());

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
        final data = decoded['data'];

        if (data is! Map<String, dynamic>) {
          throw Exception('Invalid verification response data');
        }

        final token = data['token'];

        if (token == null || token.toString().isEmpty) {
          throw Exception('Authentication token not received');
        }

        // Save authentication token
        await AuthStorage.saveToken(token.toString());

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

  // Get authentication headers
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

  // Add a new PG
  static Future<Map<String, dynamic>> addPG({
    required String pgName,
    required String address,
    required String state,
    required String city,
    required String pinCode,
    required String contactNumber,
    String coverPhoto = '',
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse(ApiConfig.addPG),
        headers: headers,
        body: jsonEncode({
          'pg_name': pgName,
          'address': address,
          'state': state,
          'city': city,
          'pincode': pinCode,
          'contact_number': contactNumber,
          'cover_photo': coverPhoto,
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

      throw Exception(decoded['message'] ?? 'Unable to add PG');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Save PG configuration
  static Future<Map<String, dynamic>> savePGConfiguration({
    required int pgId,
    required int totalRooms,
    required int totalBeds,
    required String pgType,
    required String foodType,
    required Map<String, bool> roomTypes,
    required Map<String, bool> facilities,
    required List<String> customFacilities,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse(ApiConfig.savePGConfiguration),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'total_rooms': totalRooms,
          'total_beds': totalBeds,
          'pg_type': pgType,
          'food_type': foodType,
          'room_types': roomTypes,
          'facilities': facilities,
          'custom_facilities': customFacilities,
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
        decoded['message'] ?? 'Unable to save PG configuration',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }


  // Add a new room
  static Future<Map<String, dynamic>> addRoom({
    required int pgId,
    required String roomNumber,
    required String floorNumber,
    required String roomType,
    required int totalBeds,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}rooms/add_room.php'),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'room_number': roomNumber,
          'floor_number': floorNumber,
          'room_type': roomType,
          'total_beds': totalBeds,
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

      throw Exception(decoded['message'] ?? 'Unable to add room');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Get all rooms for a selected PG
  static Future<Map<String, dynamic>> getAllRooms({
    required int pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .get(
        Uri.parse(
          '${ApiConfig.baseUrl}rooms/get_all_rooms.php?pg_id=$pgId',
        ),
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

      throw Exception(decoded['message'] ?? 'Unable to fetch rooms');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

}
