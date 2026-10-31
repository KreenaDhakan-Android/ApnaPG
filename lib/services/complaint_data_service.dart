import 'package:apna_pg/models/app_complaint.dart';

class ComplaintDataService {
  ComplaintDataService._();

  static final List<AppComplaint> complaints = [];

  // Add a new complaint.
  static void addComplaint(AppComplaint complaint) {
    complaints.add(complaint);
  }

  // Update complaint status.
  static void updateStatus({
    required String complaintId,
    required ComplaintStatus status,
    String? remarks,
    String? assignedTo,
  }) {
    final index = complaints.indexWhere(
          (complaint) => complaint.id == complaintId,
    );

    if (index == -1) return;

    complaints[index].status = status;

    if (remarks != null) {
      complaints[index].resolutionRemarks = remarks;
    }

    if (assignedTo != null) {
      complaints[index].assignedTo = assignedTo;
    }
  }
}