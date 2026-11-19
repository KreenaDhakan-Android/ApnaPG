
class PGVisitor {
  final String id;
  final int? residentId;
  final String visitorName;
  final String phone;
  final String residentName;
  final String roomNumber;
  final DateTime checkInTime;

  DateTime? checkOutTime;

  PGVisitor({
    required this.id,
    this.residentId,
    required this.visitorName,
    required this.phone,
    required this.residentName,
    required this.roomNumber,
    required this.checkInTime,
    this.checkOutTime,
  });

  // Convert API JSON into PGVisitor object
  factory PGVisitor.fromJson(Map<String, dynamic> json) {
    return PGVisitor(
      id: json['id'].toString(),
      residentId: json['resident_id'] == null
          ? null
          : int.parse(json['resident_id'].toString()),
      visitorName: json['visitor_name'] ?? '',
      phone: json['phone'] ?? '',
      residentName: json['resident_name'] ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
      checkInTime: DateTime.parse(json['check_in_time'].toString()),
      checkOutTime: json['check_out_time'] == null
          ? null
          : DateTime.parse(json['check_out_time'].toString()),
    );
  }

  // Check whether visitor is still inside
  bool get isInside => checkOutTime == null;
}
