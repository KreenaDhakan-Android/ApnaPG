import 'package:apna_pg/models/pg_visitor.dart';

class VisitorDataService {
  VisitorDataService._();

  static final List<PGVisitor> visitors = [];

  // Add new visitor
  static void addVisitor(PGVisitor visitor) {
    visitors.insert(0, visitor);
  }

  // Check out visitor
  static void checkOutVisitor(String visitorId) {
    final index = visitors.indexWhere(
          (visitor) => visitor.id == visitorId,
    );

    if (index != -1) {
      visitors[index].checkOutTime = DateTime.now();
    }
  }

  // Get visitors currently inside
  static List<PGVisitor> get activeVisitors {
    return visitors
        .where((visitor) => visitor.isInside)
        .toList();
  }

  // Get completed visitor history
  static List<PGVisitor> get visitorHistory {
    return visitors
        .where((visitor) => !visitor.isInside)
        .toList();
  }
}