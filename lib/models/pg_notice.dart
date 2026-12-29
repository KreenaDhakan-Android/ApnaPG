enum NoticeCategory {
  general,
  maintenance,
  payment,
  rules,
  events,
  emergency,
}

class PGNotice {
  final String id;
  String title;
  String description;
  NoticeCategory category;
  final DateTime createdAt;
  DateTime? expiryDate;
  final String createdBy;

  PGNotice({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    this.expiryDate,
    required this.createdBy,
  });

  bool get isExpired {
    if (expiryDate == null) return false;

    final today = DateTime.now();

    final expiry = DateTime(
      expiryDate!.year,
      expiryDate!.month,
      expiryDate!.day,
    );

    return expiry.isBefore(
      DateTime(today.year, today.month, today.day),
    );
  }
}