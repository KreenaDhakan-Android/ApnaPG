enum ComplaintStatus {
  pending,
  inProgress,
  resolved,
}

class AppComplaint {
  final String id;
  final String title;
  final String description;
  final String residentName;
  final String roomNumber;
  final String category;
  final String priority;
  final DateTime date;
  final List<String> photoPaths;

  ComplaintStatus status;
  String? resolutionRemarks;
  String? assignedTo;

  AppComplaint({
    required this.id,
    required this.title,
    required this.description,
    required this.residentName,
    required this.roomNumber,
    required this.category,
    required this.priority,
    required this.date,
    this.photoPaths = const [],
    this.status = ComplaintStatus.pending,
    this.resolutionRemarks,
    this.assignedTo,
  });
}