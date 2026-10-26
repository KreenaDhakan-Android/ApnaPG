// SHARED LIST OF ALL ROOMS OF THE PG.
// THE RESIDENT DETAILS SCREEN READS FROM HERE TO SHOW EVERY ROOM THAT STILL
// HAS A FREE BED (EXAMPLE: A VACANT ROOM 102) WHILE EDITING STAY DETAILS.
//
// THE ROOMS ARE FILLED IN TWO WAYS:
// 1. add()  -> CALLED BY THE ADD ROOM SCREEN FOR EACH NEW ROOM.
// 2. sync() -> CALLED BY THE ROOMS SCREEN WITH ITS FULL ROOMS LIST, SO ROOMS
//              ADDED EARLIER (OR LOADED FROM STORAGE) ARE INCLUDED TOO.
class RoomStore {
  RoomStore._();

  static final List<Map<String, dynamic>> rooms = [];

  static void add(Map<String, dynamic> room) {
    final String number = '${room['roomNumber'] ?? ''}'.trim();

    // A ROOM NUMBER IS KEPT ONLY ONCE.
    rooms.removeWhere(
          (r) => '${r['roomNumber'] ?? ''}'.trim() == number,
    );

    rooms.add(room);
  }

  // REPLACES THE STORED ROOMS WITH THE LATEST LIST FROM THE ROOMS SCREEN.
  // THE SAME MAP OBJECTS ARE KEPT, SO LATER CHANGES TO 'occupied' ARE SEEN.
  static void sync(List<dynamic> latest) {
    final List<Map<String, dynamic>> copy = [];

    for (final dynamic room in latest) {
      if (room is Map<String, dynamic>) {
        copy.add(room);
      } else if (room is Map) {
        copy.add(Map<String, dynamic>.from(room));
      }
    }

    rooms
      ..clear()
      ..addAll(copy);
  }
}