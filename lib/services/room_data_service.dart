
import 'package:flutter/foundation.dart';
import 'package:apna_pg/core/network/api_service.dart';

class RoomDataService {
  static final List<Map<String, dynamic>> rooms = [];

  static Future<void> loadRooms({required int pgId}) async {
    final response = await ApiService.getAllRooms(pgId: pgId);

    debugPrint('GET ROOMS RESPONSE: $response');

    final dynamic data = response['data'];
    List<dynamic> rawRooms = [];

    if (data is List) {
      rawRooms = data;
    } else if (data is Map && data['rooms'] is List) {
      rawRooms = data['rooms'] as List;
    }

    final List<Map<String, dynamic>> loaded = rawRooms
        .map<Map<String, dynamic>>(
          (r) => normalizeRoom(
        Map<String, dynamic>.from(r as Map),
        pgId,
      ),
    )
        .toList();

    rooms.removeWhere((r) => '${r['pgId']}' == '$pgId');
    rooms.addAll(loaded);
  }

  static Map<String, dynamic> normalizeRoom(
      Map<String, dynamic> r,
      int pgId,
      ) {
    final int totalBeds =
        int.tryParse('${r['total_beds'] ?? r['beds'] ?? 0}') ?? 0;

    final dynamic rawBeds = r['beds'];

    final List<Map<String, dynamic>> bedDetails = [];

    if (rawBeds is List) {
      for (final bed in rawBeds) {
        if (bed is Map) {
          bedDetails.add({
            'bedId': bed['bed_id'] ?? bed['id'],
            'bedNumber': bed['bed_number'] ?? bed['number'],
            'status': '${bed['status'] ?? 'available'}',
          });
        }
      }
    }

    final List<String> occupiedNames = bedDetails
        .where((bed) => '${bed['status']}'.toLowerCase() == 'occupied')
        .map((bed) => 'Bed ${bed['bedNumber']}')
        .toList();

    final List<Map<String, dynamic>> availableBedDetails =
    bedDetails.where((bed) {
      return '${bed['status']}'.toLowerCase() == 'available';
    }).toList();

    return <String, dynamic>{
      'roomId': r['room_id'] ?? r['id'] ?? r['roomId'],
      'pgId': r['pg_id'] ?? r['pgId'] ?? pgId,
      'roomNumber': r['room_number'] ?? r['roomNumber'],
      'floor': r['floor_number'] ?? r['floor'],
      'type': r['room_type'] ?? r['type'],
      'beds': totalBeds,
      'occupied': occupiedNames.length,
      'occupiedBeds': occupiedNames,
      'bedDetails': bedDetails,
      'availableBedDetails': availableBedDetails,
      'availableBeds': availableBedDetails
          .map((bed) => 'Bed ${bed['bedNumber']}')
          .toList(),
      'status': availableBedDetails.isEmpty ? 'Full' : 'Available',
      'rent': r['rent'] ?? r['monthly_rent'],
      'deposit': r['deposit'] ?? r['security_deposit'],
    };
  }

  static void occupyBed({
    required String roomNumber,
    required String bedName,
  }) {
    final int index = rooms.indexWhere(
          (room) =>
      '${room['roomNumber']}'.trim().toLowerCase() ==
          roomNumber.trim().toLowerCase(),
    );

    if (index == -1) return;

    final Map<String, dynamic> room = rooms[index];

    final List<Map<String, dynamic>> bedDetails =
    (room['bedDetails'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    for (final bed in bedDetails) {
      if ('Bed ${bed['bedNumber']}'.toLowerCase() ==
          bedName.toLowerCase()) {
        bed['status'] = 'occupied';
      }
    }

    room['bedDetails'] = bedDetails;

    final occupied = bedDetails
        .where((bed) => '${bed['status']}'.toLowerCase() == 'occupied')
        .toList();

    final available = bedDetails
        .where((bed) => '${bed['status']}'.toLowerCase() == 'available')
        .toList();

    room['occupiedBeds'] =
        occupied.map((bed) => 'Bed ${bed['bedNumber']}').toList();

    room['occupied'] = occupied.length;
    room['availableBedDetails'] = available;
    room['availableBeds'] =
        available.map((bed) => 'Bed ${bed['bedNumber']}').toList();

    room['status'] = available.isEmpty ? 'Full' : 'Available';
  }
}
