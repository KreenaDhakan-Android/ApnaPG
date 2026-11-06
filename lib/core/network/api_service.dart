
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
    required String phone,
    required String gender,
    required String dob,
    required String joiningDate,
    required String monthlyRent,
    required String securityDeposit,
    required String documentType,
    required String documentName,
    required String photoPath,
    required String documentPath,
  }) async {
    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}residents/add_resident.php',
      );

      // Create multipart request.
      final request = http.MultipartRequest('POST', uri);

      // Get authentication headers.
      final headers = await getAuthHeaders();

      // MultipartRequest automatically sets its own Content-Type.
      headers.remove('Content-Type');

      request.headers.addAll(headers);

      // Add resident details.
      request.fields.addAll({
        'pg_id': pgId.toString(),
        'room_id': roomId.toString(),
        'bed_number': bedNumber.toString(),
        'full_name': fullName,
        'phone': phone,
        'gender': gender,
        'dob': dob,
        'joining_date': joiningDate,
        'monthly_rent': monthlyRent,
        'security_deposit': securityDeposit,
        'document_type': documentType,
        'document_name': documentName,
      });

      // Attach profile photo.
      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          photoPath,
        ),
      );

      // Attach identity document.
      request.files.add(
        await http.MultipartFile.fromPath(
          'document',
          documentPath,
        ),
      );

      // Send request.
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map) {
        throw Exception('Invalid server response');
      }

      final responseData = Map<String, dynamic>.from(
        decodedResponse,
      );

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message'] ?? 'Unable to add resident',
        );
      }

      return Map<String, dynamic>.from(
        responseData['data'] ?? {},
      );
    } catch (e) {
      throw Exception(
        'Add Resident Error: ${e.toString()}',
      );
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

      if (response.statusCode == 201 && responseData['success'] == true) {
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

      final response = await http
          .post(
        Uri.parse(
          '${ApiConfig.baseUrl}payments/submit_payment_request.php',
        ),
        headers: headers,
        body: jsonEncode({
          'pg_id': pgId,
          'payment_type': paymentType,
          'amount': amount,
          'payment_method': paymentMethod,
          'payment_date': paymentDate,
          'reference_number': referenceNumber,
          'billing_month': billingMonth,
          'proof_path': proofPath,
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

}
