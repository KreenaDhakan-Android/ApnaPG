import 'package:apna_pg/models/pg_notice.dart';

class NoticeDataService {
  NoticeDataService._();

  static final List<PGNotice> notices = [];

  static void addNotice(PGNotice notice) {
    notices.insert(0, notice);
  }

  static void updateNotice({
    required String noticeId,
    required String wardenId,
    required String title,
    required String description,
    required NoticeCategory category,
    DateTime? expiryDate,
  }) {
    final index = notices.indexWhere(
          (notice) =>
      notice.id == noticeId &&
          notice.createdBy == wardenId,
    );

    if (index == -1) return;

    notices[index].title = title;
    notices[index].description = description;
    notices[index].category = category;
    notices[index].expiryDate = expiryDate;
  }

  static void deleteNotice({
    required String noticeId,
    required String wardenId,
  }) {
    notices.removeWhere(
          (notice) =>
      notice.id == noticeId &&
          notice.createdBy == wardenId,
    );
  }
}