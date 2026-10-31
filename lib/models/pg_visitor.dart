class PGVisitor {
  final String id;
  final String visitorName;
  final String phone;
  final String residentName;
  final String roomNumber;
  final DateTime checkInTime;

  DateTime? checkOutTime;

  PGVisitor({
    required this.id,
    required this.visitorName,
    required this.phone,
    required this.residentName,
    required this.roomNumber,
    required this.checkInTime,
    this.checkOutTime,
  });

  bool get isInside => checkOutTime == null;
}