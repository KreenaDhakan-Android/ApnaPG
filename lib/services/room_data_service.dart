class RoomDataService {
  // Shared list of rooms created from AddRoomScreen.
  static final List<Map<String, dynamic>> rooms = [];

  // Marks one bed of a room as occupied.
  static void occupyBed({
    required String roomNumber,
    required String bedName,
  }) {
    final int index = rooms.indexWhere(
          (room) =>
      '${room['roomNumber']}'.trim().toLowerCase() ==
          roomNumber.trim().toLowerCase(),
    );

    if (index == -1) {
      return;
    }

    final Map<String, dynamic> room = rooms[index];

    final List<String> occupiedBeds = room['occupiedBeds'] is List
        ? (room['occupiedBeds'] as List).map((e) => '$e').toList()
        : <String>[];

    if (!occupiedBeds.contains(bedName)) {
      occupiedBeds.add(bedName);
    }

    final int totalBeds = int.tryParse('${room['beds']}') ?? 0;

    room['occupiedBeds'] = occupiedBeds;
    room['occupied'] = occupiedBeds.length;
    room['status'] = occupiedBeds.length >= totalBeds ? 'Full' : 'Available';
  }
}