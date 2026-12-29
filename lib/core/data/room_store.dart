class RoomStore {
  RoomStore._();

  static final List<Map<String, dynamic>> rooms = [];

  // Adds a room to the list.
  static void add(Map<String, dynamic> room) {
    final number = '${room['roomNumber'] ?? ''}'.trim();

    // Avoid adding the same room number more than once.
    rooms.removeWhere(
          (r) => '${r['roomNumber'] ?? ''}'.trim() == number,
    );

    rooms.add(room);
  }

  // Updates the list whenever rooms are loaded or changed.
  static void sync(List<dynamic> latest) {
    final List<Map<String, dynamic>> updatedRooms = [];

    for (final room in latest) {
      if (room is Map<String, dynamic>) {
        updatedRooms.add(room);
      } else if (room is Map) {
        updatedRooms.add(Map<String, dynamic>.from(room));
      }
    }

    rooms
      ..clear()
      ..addAll(updatedRooms);
  }
}