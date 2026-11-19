
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../constants/api_config.dart';
import 'auth_storage.dart';
import 'dart:io';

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

  // Resident Login
  static Future<Map<String, dynamic>> residentLogin({
    required String email,
    required String password,
  }) async {
    final response = await login(
      email: email,
      password: password,
    );

    final data = response['data'];

    if (data is! Map<String, dynamic> ||
        data['role'] != 'resident') {
      await AuthStorage.removeToken();
      throw Exception('This account is not registered as a resident');
    }

    return response;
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

  // Get all PGs belonging to the logged-in owner
  // Get all PGs belonging to the logged-in owner

  static Future<Map<String, dynamic>> getAllPGs() async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final url = Uri.parse(
        '${ApiConfig.baseUrl}pg/get_all_pgs.php',
      );

      print('========== GET ALL PGs DEBUG ==========');
      print('REQUEST METHOD: GET');
      print('REQUEST URL: $url');

      final response = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 15));

      print('STATUS CODE: ${response.statusCode}');
      print('RAW RESPONSE: ${response.body}');
      print('=======================================');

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

  // Delete a room.
  static Future<Map<String, dynamic>> deleteRoom({
    required int roomId,
    required int pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}rooms/delete_room.php'),
        headers: headers,
        body: jsonEncode({
          'room_id': roomId,
          'pg_id': pgId,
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

      throw Exception(decoded['message'] ?? 'Unable to delete room');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateRoom({
    required int roomId,
    required int pgId,
    required String roomNumber,
    required String floorNumber,
    required String roomType,
    required int totalBeds,
  }) async {
    final headers = await getAuthHeaders();

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}rooms/update_room.php'),
      headers: headers,
      body: jsonEncode({
        'room_id': roomId,
        'pg_id': pgId,
        'room_number': roomNumber,
        'floor_number': floorNumber,
        'room_type': roomType,
        'total_beds': totalBeds,
      }),
    );

    final Map<String, dynamic> responseData =
    jsonDecode(response.body);

    if (response.statusCode == 200 &&
        responseData['success'] == true) {
      return Map<String, dynamic>.from(responseData['data']);
    }

    throw Exception(
      responseData['message'] ?? 'Failed to update room',
    );
  }

  static Future<Map<String, dynamic>> addResident({
    required int pgId,
    required int roomId,
    required int bedNumber,
    required String fullName,
    required String email,
    required String phone,
    required String gender,
    required String dob,
    required String joiningDate,
    required String monthlyRent,
    required String securityDeposit,
    required String depositPaid,
    required String documentType,
    required String documentName,
    required String photoPath,
    required String documentPath,
    Map<String, dynamic>? documentDetails,
  }) async {
    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}residents/add_resident.php',
      );

      final request = http.MultipartRequest('POST', uri);

      final headers = await getAuthHeaders();
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      debugPrint('JOINING DATE SENT: $joiningDate');
      debugPrint('DEPOSIT PAID AMOUNT SENT: $depositPaid');

      request.fields.addAll({
        'pg_id': pgId.toString(),
        'room_id': roomId.toString(),
        'bed_number': bedNumber.toString(),
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'gender': gender,
        'dob': dob,
        'joining_date': joiningDate,
        'monthly_rent': monthlyRent,
        'security_deposit': securityDeposit,
        'deposit_paid_amount': depositPaid,
        'document_type': documentType,
        'document_name': documentName,
        'document_details': jsonEncode(documentDetails ?? {}),
      });

      request.files.add(
        await http.MultipartFile.fromPath('photo', photoPath),
      );

      request.files.add(
        await http.MultipartFile.fromPath('document', documentPath),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(streamedResponse);
      final decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map) {
        throw Exception('Invalid server response');
      }

      final responseData = Map<String, dynamic>.from(decodedResponse);

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message'] ?? 'Unable to add resident',
        );
      }

      return Map<String, dynamic>.from(
        responseData['data'] ?? {},
      );
    } catch (e) {
      throw Exception('Add Resident Error: ${e.toString()}');
    }
  }


  static Future<Map<String, dynamic>> addWarden({
    required int pgId,
    required Map<String, dynamic> wardenData,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}wardens/add_warden.php'),
      );

      final headers = await getAuthHeaders();

      headers.remove('Content-Type');

      request.headers.addAll(headers);

      request.fields.addAll({
        'pg_id': pgId.toString(),
        'full_name': wardenData['name']?.toString() ?? '',
        'phone': wardenData['phone']?.toString() ?? '',
        'email': wardenData['email']?.toString() ?? '',
        'dob': wardenData['dob']?.toString() ?? '',
        'gender': wardenData['gender']?.toString() ?? '',
        'document_type': wardenData['documentType']?.toString() ?? '',
        'document_name': wardenData['documentName']?.toString() ?? '',
        'floors': jsonEncode(wardenData['floors'] ?? []),
        'salary': wardenData['salary'].toString(),
        'salary_day': wardenData['salaryDay'].toString(),
        'shift_start': wardenData['shiftStart']?.toString() ?? '',
        'shift_end': wardenData['shiftEnd']?.toString() ?? '',
        'working_days': jsonEncode(wardenData['workingDays'] ?? []),
        'joining_date': wardenData['joiningDate']?.toString() ?? '',
        'notes': wardenData['notes']?.toString() ?? '',
      });

      final photoPath = wardenData['photoPath']?.toString() ?? '';
      final documentPath = wardenData['documentPath']?.toString() ?? '';

      if (photoPath.isEmpty || documentPath.isEmpty) {
        throw Exception('Warden photo and identity document are required');
      }

      request.files.add(
        await http.MultipartFile.fromPath('photo', photoPath),
      );

      request.files.add(
        await http.MultipartFile.fromPath('document', documentPath),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(streamedResponse);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 &&
          responseData['success'] == true) {
        return Map<String, dynamic>.from(responseData['data']);
      }

      throw Exception(
        responseData['message'] ?? 'Unable to add warden',
      );
    } catch (e) {
      throw Exception('Add warden failed: $e');
    }
  }


  // Get all wardens for a selected PG
  static Future<Map<String, dynamic>> getAllWardens({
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
          '${ApiConfig.baseUrl}wardens/get_all_wardens.php?pg_id=$pgId',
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

      throw Exception(
        decoded['message'] ?? 'Unable to fetch wardens',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Get all residents for a selected PG
  static Future<Map<String, dynamic>> getAllResidents({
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
          '${ApiConfig.baseUrl}residents/get_all_residents.php?pg_id=$pgId',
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

      throw Exception(
        decoded['message'] ?? 'Unable to fetch residents',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Add a new payment (Owner / Warden)
  static Future<Map<String, dynamic>> addPayment({
    required int pgId,
    required int residentId,
    required String paymentType,
    required String amount,
    required String paymentMethod,
    required String paymentDate,
    String referenceNumber = '',
    String billingMonth = '',
    String description = '',
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}payments/add_payment.php'),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'resident_id': residentId,
          'payment_type': paymentType,
          'amount': amount,
          'payment_method': paymentMethod,
          'payment_date': paymentDate,
          'reference_number': referenceNumber,
          'billing_month': billingMonth,
          'description': description,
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

      throw Exception(decoded['message'] ?? 'Unable to record payment');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Get all payments for a selected PG
  static Future<Map<String, dynamic>> getAllPayments({
    required int pgId,
    int? residentId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      String url =
          '${ApiConfig.baseUrl}payments/get_all_payments.php?pg_id=$pgId';

      if (residentId != null && residentId > 0) {
        url += '&resident_id=$residentId';
      }

      final response = await http
          .get(
        Uri.parse(url),
        headers: headers,
      )
          .timeout(const Duration(seconds: 15));

      // TEMPORARY DEBUG LOGS
      print('GET PAYMENTS STATUS CODE: ${response.statusCode}');
      print('GET PAYMENTS URL: $url');
      print('GET PAYMENTS RAW RESPONSE: ${response.body}');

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
        decoded['message'] ?? 'Unable to fetch payments',
      );
    } on FormatException catch (e) {
      print('PAYMENTS JSON FORMAT ERROR: $e');
      throw Exception('Invalid response received from server');
    } catch (e) {
      print('GET PAYMENTS ERROR: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> deleteResident({
    required int pgId,
    required int residentId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}residents/delete_resident.php'),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'resident_id': residentId,
        }),
      ).timeout(const Duration(seconds: 15));

      final Map<String, dynamic> responseData =
      jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        return responseData;
      }

      throw Exception(
        responseData['message'] ?? 'Unable to delete resident',
      );
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Delete a warden (soft delete).
  static Future<Map<String, dynamic>> deleteWarden({
    required int pgId,
    required int wardenId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}wardens/delete_warden.php'),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'warden_id': wardenId,
        }),
      )
          .timeout(const Duration(seconds: 15));

      debugPrint('DELETE WARDEN STATUS: ${response.statusCode}');
      debugPrint('DELETE WARDEN RESPONSE: ${response.body}');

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
        decoded['message'] ?? 'Unable to delete warden',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      throw Exception(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // Submit payment request (Resident)
  // Submit payment request (Resident)
  static Future<Map<String, dynamic>> submitPaymentRequest({
    required int pgId,
    required String paymentType,
    required String amount,
    required String paymentMethod,
    required String paymentDate,
    String referenceNumber = '',
    String billingMonth = '',
    String proofPath = '',
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      // MultipartRequest sets its own Content-Type with the boundary.
      headers.remove('Content-Type');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${ApiConfig.baseUrl}payments/submit_payment_request.php',
        ),
      );

      request.headers.addAll(headers);

      request.fields.addAll({
        'pg_id': pgId.toString(),
        'payment_type': paymentType,
        'amount': amount,
        'payment_method': paymentMethod,
        'payment_date': paymentDate,
        'reference_number': referenceNumber,
        'billing_month': billingMonth,
      });

      // Upload the screenshot file itself (field name must be "proof").
      if (proofPath.isNotEmpty && await File(proofPath).exists()) {
        request.files.add(
          await http.MultipartFile.fromPath('proof', proofPath),
        );
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(streamedResponse);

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
        decoded['message'] ?? 'Unable to submit payment request',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Approve or reject a resident payment request (Owner / Warden)
  static Future<Map<String, dynamic>> updatePaymentStatus({
    required int paymentId,
    required String status,
    String rejectReason = '',
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse(
          '${ApiConfig.baseUrl}payments/update_payment_status.php',
        ),
        headers: headers,
        body: jsonEncode({
          'payment_id': paymentId,
          'status': status,
          'reject_reason': rejectReason,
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
        decoded['message'] ?? 'Unable to update payment status',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateResident({
    required int pgId,
    required int residentId,
    required String fullName,
    required String phone,
    required String gender,
    required String dob,
    required String joiningDate,
    required double monthlyRent,
    required double securityDeposit,
    required int? bedId,
    String? email,
    String? address,
    String? photoPath,
    String? documentPath,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}residents/update_resident.php',
    );

    final response = await http.put(
      url,
      headers: await getAuthHeaders(),
      body: jsonEncode({
        'pg_id': pgId,
        'resident_id': residentId,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'gender': gender,
        'dob': dob,
        'address': address,
        'joining_date': joiningDate,
        'monthly_rent': monthlyRent,
        'security_deposit': securityDeposit,
        'bed_id': bedId,
        'photo_path': photoPath,
        'document_path': documentPath,
      }),
    );

    final Map<String, dynamic> data =
    jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Failed to update resident',
    );
  }

  Future<Map<String, dynamic>> updateWarden({
    required int pgId,
    required int wardenId,
    required Map<String, dynamic> wardenData,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${ApiConfig.baseUrl}/wardens/update_warden.php',
      ),
    );

    final headers = await getAuthHeaders();

    // MultipartRequest sets its own Content-Type boundary.
    headers.remove('Content-Type');

    request.headers.addAll(headers);

    request.fields['pg_id'] = pgId.toString();
    request.fields['warden_id'] = wardenId.toString();

    request.fields['full_name'] =
        (wardenData['name'] ?? wardenData['full_name'] ?? '').toString();

    request.fields['phone'] =
        (wardenData['phone'] ?? '').toString();

    request.fields['dob'] =
        (wardenData['dob'] ?? '').toString();

    request.fields['gender'] =
        (wardenData['gender'] ?? '').toString();

    request.fields['floors'] = jsonEncode(
      wardenData['floors'] ?? [],
    );

    request.fields['salary'] =
        (wardenData['salary'] ?? wardenData['monthly_salary'] ?? '').toString();

    request.fields['shift_start'] =
        (wardenData['shiftStart'] ?? wardenData['shift_start'] ?? '').toString();

    request.fields['shift_end'] =
        (wardenData['shiftEnd'] ?? wardenData['shift_end'] ?? '').toString();

    request.fields['joining_date'] =
        (wardenData['joiningDate'] ?? wardenData['joining_date'] ?? '').toString();

    // Upload a new photo only when a local photo has been selected.
    final photoPath = (wardenData['photoPath'] ?? '').toString();

    if (photoPath.isNotEmpty &&
        !photoPath.startsWith('http') &&
        await File(photoPath).exists()) {
      request.files.add(
        await http.MultipartFile.fromPath('photo', photoPath),
      );
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    final Map<String, dynamic> responseData =
    jsonDecode(response.body);

    if (response.statusCode == 200 &&
        responseData['success'] == true) {
      return responseData;
    }

    throw Exception(
      responseData['message'] ?? 'Unable to update warden',
    );
  }

  // Add this method INSIDE your existing ApiService class.
  // Do not replace your complete api_service.dart file.

  static Future<Map<String, dynamic>> reversePayment({
    required int paymentId,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}payments/reverse_payment.php'),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'payment_id': paymentId,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> decoded =
      jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Payment reversal failed');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updatePG({
    required int pgId,
    required String pgName,
    required String address,
    required String state,
    required String city,
    required String pinCode,
    required String contactNumber,
    required String coverPhoto,
  }) async {
    try {
      final headers = await getAuthHeaders();

      // Check authentication.
      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .put(
        Uri.parse(ApiConfig.updatePG),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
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

      throw Exception(
        decoded['message'] ?? 'Unable to update PG details',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Add Notice
  static Future<Map<String, dynamic>> addNotice({
    required int pgId,
    required String title,
    required String description,
    String category = 'general',
    String targetAudience = 'all',
    String status = 'published',
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse(ApiConfig.addNotice),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'pg_id': pgId,
          'title': title,
          'description': description,
          'category': category,
          'target_audience': targetAudience,
          'status': status,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'Failed to publish notice');
    } catch (e) {
      rethrow;
    }
  }

  // Get Notices
  static Future<Map<String, dynamic>> getNotices({
    required int pgId,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('${ApiConfig.getNotices}?pg_id=$pgId'),
        headers: await getAuthHeaders(),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'Failed to fetch notices');
    } catch (e) {
      rethrow;
    }
  }

  // Delete Notice
  static Future<Map<String, dynamic>> deleteNotice({
    required int pgId,
    required int noticeId,
  }) async {
    try {
      final response = await http
          .delete(
        Uri.parse(ApiConfig.deleteNotice),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'pg_id': pgId,
          'notice_id': noticeId,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'Failed to delete notice');
    } catch (e) {
      rethrow;
    }
  }

  // UPDATE NOTICE
  static Future<Map<String, dynamic>> updateNotice({
    required int pgId,
    required int noticeId,
    required String title,
    required String description,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse(ApiConfig.updateNotice),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'pg_id': pgId,
          'notice_id': noticeId,
          'title': title,
          'description': description,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return Map<String, dynamic>.from(data);
      }

      throw Exception(
        data['message'] ?? 'Failed to update notice',
      );
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // ADD EXPENSE
  // ============================================================

  static Future<Map<String, dynamic>> addExpense({
    required int pgId,
    required String title,
    required String category,
    required double amount,
    required String paymentMethod,
    required String expenseDate,
    String description = '',
    String receiptPath = '',
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.post(
        Uri.parse(ApiConfig.addExpense),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'title': title,
          'category': category,
          'amount': amount,
          'payment_method': paymentMethod,
          'expense_date': expenseDate,
          'description': description,
          'receipt_path': receiptPath,
        }),
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Unable to add expense');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // GET ALL EXPENSES
  // ============================================================

  static Future<Map<String, dynamic>> getAllExpenses({
    required int pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.getAllExpenses}?pg_id=$pgId'),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Unable to fetch expenses');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // UPDATE EXPENSE
  // ============================================================

  static Future<Map<String, dynamic>> updateExpense({
    required int pgId,
    required int expenseId,
    required String title,
    required String category,
    required double amount,
    required String paymentMethod,
    required String expenseDate,
    String description = '',
    String receiptPath = '',
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.put(
        Uri.parse(ApiConfig.updateExpense),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'expense_id': expenseId,
          'title': title,
          'category': category,
          'amount': amount,
          'payment_method': paymentMethod,
          'expense_date': expenseDate,
          'description': description,
          'receipt_path': receiptPath,
        }),
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Unable to update expense');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // DELETE EXPENSE
  // ============================================================

  static Future<Map<String, dynamic>> deleteExpense({
    required int pgId,
    required int expenseId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.delete(
        Uri.parse(ApiConfig.deleteExpense),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'expense_id': expenseId,
        }),
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Unable to delete expense');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // GET ALL COMPLAINTS FOR A SELECTED PG
  static Future<Map<String, dynamic>> getAllComplaints({
    required int pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}complaints/get_all_complaints.php?pg_id=$pgId',
        ),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(
        decoded['message'] ?? 'Unable to fetch complaints',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // UPDATE COMPLAINT STATUS
  static Future<Map<String, dynamic>> updateComplaintStatus({
    required int pgId,
    required int complaintId,
    required String status,
    String resolutionNote = '',
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.patch(
        Uri.parse(
          '${ApiConfig.baseUrl}complaints/update_complaint_status.php',
        ),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'complaint_id': complaintId,
          'status': status,
          'resolution_note': resolutionNote,
        }),
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(
        decoded['message'] ?? 'Unable to update complaint status',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // GET ALL NOTIFICATIONS
  // ============================================================

  static Future<Map<String, dynamic>> getAllNotifications({
    required int pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.getAllNotifications}?pg_id=$pgId',
        ),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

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
        decoded['message'] ?? 'Unable to fetch notifications',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // MARK NOTIFICATION AS READ
  // ============================================================

  static Future<Map<String, dynamic>> markNotificationAsRead({
    required int pgId,
    required int notificationId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.post(
        Uri.parse(ApiConfig.markNotificationAsRead),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'notification_id': notificationId,
        }),
      ).timeout(const Duration(seconds: 15));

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
        decoded['message'] ?? 'Unable to mark notification as read',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // MARK ALL NOTIFICATIONS AS READ
  // ============================================================

  static Future<Map<String, dynamic>> markAllNotificationsAsRead({
    required int pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.post(
        Uri.parse(ApiConfig.markAllNotificationsAsRead),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
        }),
      ).timeout(const Duration(seconds: 15));

      debugPrint('MARK ALL READ URL: ${ApiConfig.markAllNotificationsAsRead}');
      debugPrint('MARK ALL READ STATUS: ${response.statusCode}');
      debugPrint('MARK ALL READ RESPONSE: ${response.body}');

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
        decoded['message'] ?? 'Unable to mark all notifications as read',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // DELETE NOTIFICATION
  // ============================================================

  static Future<Map<String, dynamic>> deleteNotification({
    required int pgId,
    required int notificationId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.post(
        Uri.parse(ApiConfig.deleteNotification),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'notification_id': notificationId,
        }),
      ).timeout(const Duration(seconds: 15));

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
        decoded['message'] ?? 'Unable to delete notification',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // RESIDENT FORGOT PASSWORD
  // ============================================================

  // Send resident password-reset OTP
  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.forgotPassword),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email}),
      ).timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Unable to send OTP');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Verify resident password-reset OTP
  static Future<Map<String, dynamic>> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.verifyResetOtp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'otp': otp,
        }),
      ).timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'OTP verification failed');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Reset resident password
  static Future<Map<String, dynamic>> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.resetPassword),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'reset_token': resetToken,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      ).timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(decoded['message'] ?? 'Password reset failed');
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

// RESIDENT CHANGE PASSWORD
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        return {
          'success': false,
          'message': 'Please login again.',
        };
      }

      final response = await http
          .post(
        Uri.parse(ApiConfig.changePassword),
        headers: headers,
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final responseData = jsonDecode(response.body);

      if (responseData is Map<String, dynamic>) {
        return responseData;
      }

      return {
        'success': false,
        'message': 'Invalid server response.',
      };
    } on SocketException {
      return {
        'success': false,
        'message': 'No internet connection.',
      };
    } on FormatException {
      return {
        'success': false,
        'message': 'Invalid server response.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Something went wrong: $e',
      };
    }
  }

  // Get room details of the logged-in resident
  static Future<Map<String, dynamic>> getMyRoomDetails() async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}residents/get_my_room_details.php',
        ),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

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
        decoded['message'] ?? 'Unable to fetch room details',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }


  // Get payment summary of the logged-in resident
  static Future<Map<String, dynamic>> getMyPaymentSummary({
    required String billingMonth,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}residents/get_my_payment_summary.php',
      ).replace(
        queryParameters: {
          'billing_month': billingMonth,
        },
      );

      final response = await http.get(
        uri,
        headers: headers,
      ).timeout(const Duration(seconds: 15));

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
        decoded['message'] ?? 'Unable to fetch payment summary',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Get Published Notices for Resident or Warden
  static Future<Map<String, dynamic>> getPublishedNotices({
    required int pgId,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('${ApiConfig.getPublishedNotices}?pg_id=$pgId'),
        headers: await getAuthHeaders(),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      throw Exception(
        data['message'] ?? 'Failed to fetch published notices',
      );
    } catch (e) {
      rethrow;
    }
  }

  // ADD RESIDENT COMPLAINT

  // ADD RESIDENT COMPLAINT WITH IMAGES
  static Future<Map<String, dynamic>> addComplaint({
    required int pgId,
    required String title,
    required String description,
    required String category,
    required String priority,
    List<String> imagePaths = const [],
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      if (imagePaths.length > 3) {
        throw Exception('Maximum 3 images are allowed');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${ApiConfig.baseUrl}complaints/add_complaint.php',
        ),
      );

      // MultipartRequest automatically sets Content-Type boundary.
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      // Complaint fields
      request.fields.addAll({
        'pg_id': pgId.toString(),
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
      });

      // Attach selected images
      for (final imagePath in imagePaths) {
        if (await File(imagePath).exists()) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'images[]',
              imagePath,
            ),
          );
        } else {
          throw Exception('Selected image not found');
        }
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode == 201 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(
        decoded['message'] ?? 'Unable to submit complaint',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }


  // GET MY COMPLAINTS
  static Future<Map<String, dynamic>> getMyComplaints({
    required int pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}complaints/get_my_complaints.php?pg_id=$pgId',
        ),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        return decoded;
      }

      throw Exception(
        decoded['message'] ?? 'Unable to fetch complaints',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> wardenLogin({
    required String email,
    required String password,
  }) async {
    final response = await login(
      email: email,
      password: password,
    );

    final data = response['data'];

    if (data is! Map || data['role'] != 'warden') {
      await AuthStorage.removeToken();

      throw Exception(
        'This account is not registered as a warden',
      );
    }

    return response;
  }

  static Future<Map<String, dynamic>> getWardenDashboard() async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .get(
        Uri.parse(
          '${ApiConfig.baseUrl}wardens/get_warden_dashboard.php',
        ),
        headers: headers,
      )
          .timeout(const Duration(seconds: 15));

      final decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid response received from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decodedResponse['success'] == true) {
        return decodedResponse;
      }

      throw Exception(
        decodedResponse['message'] ?? 'Unable to fetch warden dashboard',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }


// ================= VISITOR APIs =================

// Get all visitors

// Get all visitors
  static Future<Map<String, dynamic>> getAllVisitors({
    int? pgId,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      Uri uri = Uri.parse(ApiConfig.getAllVisitors);

      // Owner passes the selected PG ID.
      if (pgId != null && pgId > 0) {
        uri = uri.replace(
          queryParameters: {
            'pg_id': pgId.toString(),
          },
        );
      }

      final response = await http.get(
        uri,
        headers: headers,
      ).timeout(const Duration(seconds: 15));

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
        decoded['message'] ?? 'Unable to fetch visitors',
      );

    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }

  }


// Add visitor
  static Future<Map<String, dynamic>> addVisitor({
    required int residentId,
    required String visitorName,
    required String phone,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.addVisitor),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'resident_id': residentId,
          'visitor_name': visitorName,
          'phone': phone,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to add visitor: $e',
        'data': null,
      };
    }
  }

// Check out visitor
  static Future<Map<String, dynamic>> checkOutVisitor({
    required int visitorId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.checkOutVisitor),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'visitor_id': visitorId,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check out visitor: $e',
        'data': null,
      };
    }
  }

  static Future<Map<String, dynamic>> getWardenRecentActivities() async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final url = Uri.parse(
        '${ApiConfig.baseUrl}wardens/get_recent_activities.php',
      );

      final response = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 15));

      debugPrint('RECENT ACTIVITIES URL: $url');
      debugPrint('RECENT ACTIVITIES STATUS: ${response.statusCode}');
      debugPrint('RECENT ACTIVITIES RAW RESPONSE: ${response.body}');

      final decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid response received from server');
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decodedResponse['success'] == true) {
        return decodedResponse;
      }

      throw Exception(
        decodedResponse['message'] ?? 'Unable to fetch recent activities',
      );
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }

  // Send an in-app payment reminder to a resident (Owner / Warden)
  static Future<Map<String, dynamic>> sendPaymentReminder({
    required int pgId,
    required int residentId,
    required String billingMonth,
    required int amount,
  }) async {
    try {
      final headers = await getAuthHeaders();

      if (!headers.containsKey('Authorization')) {
        throw Exception('Please login first');
      }

      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}payments/send_payment_reminder.php'),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'resident_id': residentId,
          'billing_month': billingMonth,
          'amount': amount,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response format from server');
      }

      // Return the response even when success is false (for example the
      // 24-hour cooldown) so the screen can show the server's message.
      return decoded;
    } on FormatException {
      throw Exception('Invalid response received from server');
    } catch (e) {
      rethrow;
    }
  }
}
