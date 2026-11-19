class ApiConfig {
  // Base URL of the ApnaPG PHP backend
  static const String baseUrl =
      'http://10.143.75.72/APIs/apna_pg_api/';

  // Authentication APIs
  static const String registerOwner =
      '${baseUrl}auth/register_owner.php';

  static const String login =
      '${baseUrl}auth/login.php';

  static const String logout =
      '${baseUrl}auth/logout.php';

  // Email OTP APIs
  static const String verifyEmailOtp =
      '${baseUrl}auth/verify_email_otp.php';

  static const String resendEmailOtp =
      '${baseUrl}auth/resend_email_otp.php';

  // PG APIs
  static const String addPG =
      '${baseUrl}pg/add_pg.php';

  static const String savePGConfiguration =
      '${baseUrl}pg/save_pg_configuration.php';

  static const String updatePG =
      '${baseUrl}pg/update_pg.php';

  // Notice APIs
  static const String addNotice =
      '${baseUrl}notices/add_notice.php';

  static const String getNotices =
      '${baseUrl}notices/get_all_notices.php';

  static const String deleteNotice =
      '${baseUrl}notices/delete_notice.php';

  static const String updateNotice =
      '${baseUrl}notices/update_notice.php';

  // Expense APIs
  static const String addExpense =
      '${baseUrl}expenses/add_expense.php';

  static const String getAllExpenses =
      '${baseUrl}expenses/get_all_expenses.php';

  static const String updateExpense =
      '${baseUrl}expenses/update_expense.php';

  static const String deleteExpense =
      '${baseUrl}expenses/delete_expense.php';

  static const String getAllNotifications =
      '${baseUrl}notifications/get_all_notifications.php';

  static const String markNotificationAsRead =
      '${baseUrl}notifications/mark_as_read.php';

  static const String markAllNotificationsAsRead =
      '${baseUrl}notifications/mark_all_as_read.php';

  static const String deleteNotification =
      '${baseUrl}notifications/delete_notification.php';

  // Resident Password Reset APIs
  static const String forgotPassword =
      '${baseUrl}auth/forgot_password.php';

  static const String verifyResetOtp =
      '${baseUrl}auth/verify_reset_otp.php';

  static const String resetPassword =
      '${baseUrl}auth/reset_password.php';

  // Resident Change Password API
  static const String changePassword =
      '${baseUrl}auth/change_password.php';

  static const String getPublishedNotices =
      '${baseUrl}notices/get_published_notices.php';

  // Warden Dashboard API
  static const String getWardenDashboard =
      '${baseUrl}wardens/get_warden_dashboard.php';

  // Visitor APIs
  static const String getAllVisitors =
      '${baseUrl}visitors/get_all_visitors.php';

  static const String addVisitor =
      '${baseUrl}visitors/add_visitor.php';

  static const String checkOutVisitor =
      '${baseUrl}visitors/check_out_visitor.php';
}