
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

  static const String addPG =
      '${baseUrl}pg/add_pg.php';

  // Save PG configuration
  static const String savePGConfiguration =
      '${baseUrl}pg/save_pg_configuration.php';
}
