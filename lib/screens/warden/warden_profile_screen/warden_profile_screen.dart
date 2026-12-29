import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/api_config.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/screens/warden/warden_password_reset_screen/warden_password_reset_screen.dart';
import 'package:apna_pg/screens/warden/warden_help_support_screen/warden_help_support_screen.dart';

class WardenProfileScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const WardenProfileScreen({
    super.key,
    this.onBack,
  });

  @override
  State<WardenProfileScreen> createState() => _WardenProfileScreenState();
}

class _WardenProfileScreenState extends State<WardenProfileScreen> {
  static const Color primaryBlue = Color(0xFF06498E);
  static const Color darkBlue = Color(0xFF043F84);
  static const Color backgroundColor = Color(0xFFF5F9FF);
  static const Color textColor = Color(0xFF1E3A5F);
  static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  bool _isLoading = true;
  String? _errorMessage;

  String _wardenName = 'Not available';
  String _wardenId = 'Not available';
  String _phone = 'Not available';
  String _email = 'Not available';
  String _photoPath = '';

  String _pgName = 'Not available';
  String _pgAddress = 'Not available';
  String _pgContact = 'Not available';
  String _totalResidents = 'Not available';

  final TextEditingController _currentPasswordController =
  TextEditingController();

  final TextEditingController _newPasswordController =
  TextEditingController();

  final TextEditingController _confirmPasswordController =
  TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    _loadWardenProfile();
  }

  Future<void> _loadWardenProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getWardenDashboard();

      final rawData = response['data'];

      final Map<String, dynamic> data = rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : response;

      final rawWarden = data['warden'];
      final rawPg = data['pg'];
      final rawResidents = data['residents'];

      final Map<String, dynamic> warden = rawWarden is Map
          ? Map<String, dynamic>.from(rawWarden)
          : {};

      final Map<String, dynamic> pg = rawPg is Map
          ? Map<String, dynamic>.from(rawPg)
          : {};

      // Warden ID
      final rawId = warden['warden_id'] ?? warden['id'];

      String formattedId = 'Not available';

      if (rawId != null && rawId.toString().trim().isNotEmpty) {
        final id = rawId.toString().trim();

        formattedId = id.startsWith('WRD')
            ? id
            : 'WRD${id.padLeft(3, '0')}';
      }

      // PG address
      final addressParts = [
        pg['address'],
        pg['city'],
        pg['state'],
        pg['pincode'],
      ]
          .where(
            (value) =>
        value != null && value.toString().trim().isNotEmpty,
      )
          .map((value) => value.toString().trim())
          .toList();

      // Resident count
      dynamic residentCount;

      if (rawResidents is Map) {
        residentCount = rawResidents['total_residents'] ??
            rawResidents['count'] ??
            rawResidents['total'];
      } else if (rawResidents is List) {
        residentCount = rawResidents.length;
      } else if (rawResidents is num) {
        residentCount = rawResidents;
      }

      residentCount ??= data['total_residents'] ??
          data['resident_count'] ??
          data['residents_count'] ??
          0;

      // Warden profile image path
      final photoPath = _value(
        warden['photo_path'] ??
            warden['photo_url'] ??
            warden['profile_image'],
        fallback: '',
      );

      debugPrint('WARDEN DATA: $warden');
      debugPrint('WARDEN PHOTO PATH: $photoPath');

      if (!mounted) return;

      setState(() {
        _wardenName = _value(
          warden['full_name'] ?? warden['name'],
        );

        _wardenId = formattedId;

        _phone = _value(warden['phone']);
        _email = _value(warden['email']);
        _photoPath = photoPath;

        _pgName = _value(pg['pg_name'] ?? pg['name']);

        _pgAddress = addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Not available';

        _pgContact = _value(
          pg['contact_number'] ?? pg['phone'],
        );

        _totalResidents = '$residentCount Residents';

        _isLoading = false;
      });

      debugPrint('WARDEN IMAGE URL: $_profileImageUrl');
    } catch (e) {
      debugPrint('Warden profile error: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _value(
      dynamic value, {
        String fallback = 'Not available',
      }) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString().trim();
  }

  String? get _profileImageUrl {
    if (_photoPath.isEmpty) return null;

    final photoPath = _photoPath.trim();

    // If API already returns a complete URL
    if (photoPath.startsWith('http://') ||
        photoPath.startsWith('https://')) {
      return photoPath;
    }

    final baseUrl = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl
        : '${ApiConfig.baseUrl}/';

    // Handle relative image path
    final path = photoPath.startsWith('/')
        ? photoPath.substring(1)
        : photoPath;

    return '$baseUrl$path';
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F9FF),
            Color(0xFFF8FAFC),
            Color(0xFFEAF3FF),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 18),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primaryBlue,
                    ),
                  ),
                ),

              if (_errorMessage != null) _buildErrorMessage(),

              _buildProfileCard(),

              const SizedBox(height: 28),

              _buildSectionTitle(
                'Personal Information',
                'Your registered warden details',
              ),

              const SizedBox(height: 14),

              _buildInformationCard(),

              const SizedBox(height: 28),

              _buildSectionTitle(
                'Assigned PG Details',
                'Information about your assigned PG',
              ),

              const SizedBox(height: 14),

              _buildPgDetailsCard(),

              const SizedBox(height: 28),

              _buildSectionTitle(
                'Account Settings',
                'Manage your account security',
              ),

              const SizedBox(height: 14),

              _buildSettingsCard(context),

              const SizedBox(height: 24),

              _buildLogoutButton(),

              const SizedBox(height: 20),

              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 22,
                      height: 1,
                      color: borderColor,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'ApnaPG • Warden Portal',
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 22,
                      height: 1,
                      color: borderColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 46,
          margin: const EdgeInsets.only(top: 3),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [primaryBlue, darkBlue],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Profile',
                style: TextStyle(
                  color: textColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'View your personal and account details.',
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _loadWardenProfile,
          icon: const Icon(
            Icons.refresh_rounded,
            color: primaryBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        _errorMessage!,
        style: TextStyle(
          color: Colors.red.shade700,
          fontSize: 13,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryBlue, darkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              top: -45,
              right: -35,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Positioned(
              bottom: -55,
              left: -40,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 26,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.30),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Container(
                        height: 88,
                        width: 88,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.65),
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: _profileImageUrl != null
                              ? Image.network(
                            _profileImageUrl!,
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            headers: const {
                              'Accept': 'image/*',
                            },
                            errorBuilder: (
                                context,
                                error,
                                stackTrace,
                                ) {
                              debugPrint(
                                'WARDEN IMAGE ERROR: $error',
                              );
                              debugPrint(
                                'IMAGE URL: $_profileImageUrl',
                              );

                              return const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 48,
                              );
                            },
                          )
                              : const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isLoading ? 'Loading...' : _wardenName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Warden ID: $_wardenId',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            color: Color(0xFFB9F6CA),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Registered Warden',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 38,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [primaryBlue, darkBlue],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: secondaryTextColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 8,
      ),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _ProfileInfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            value: _isLoading ? 'Loading...' : _wardenName,
          ),
          const _ProfileDivider(),
          _ProfileInfoRow(
            icon: Icons.badge_outlined,
            label: 'Warden ID',
            value: _isLoading ? 'Loading...' : _wardenId,
          ),
          const _ProfileDivider(),
          _ProfileInfoRow(
            icon: Icons.phone_outlined,
            label: 'Mobile Number',
            value: _isLoading ? 'Loading...' : _phone,
          ),
          const _ProfileDivider(),
          _ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: _isLoading ? 'Loading...' : _email,
          ),
        ],
      ),
    );
  }

  Widget _buildPgDetailsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 8,
      ),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _ProfileInfoRow(
            icon: Icons.apartment_rounded,
            label: 'PG Name',
            value: _isLoading ? 'Loading...' : _pgName,
          ),
          const _ProfileDivider(),
          _ProfileInfoRow(
            icon: Icons.location_on_outlined,
            label: 'PG Address',
            value: _isLoading ? 'Loading...' : _pgAddress,
          ),
          const _ProfileDivider(),
          _ProfileInfoRow(
            icon: Icons.phone_outlined,
            label: 'PG Contact',
            value: _isLoading ? 'Loading...' : _pgContact,
          ),
          const _ProfileDivider(),
          _ProfileInfoRow(
            icon: Icons.groups_outlined,
            label: 'Total Residents',
            value: _isLoading ? 'Loading...' : _totalResidents,
          ),
        ],
      ),
    );
  }

  // ACCOUNT SETTINGS - SAME DESIGN AS RESIDENT PROFILE

  Widget _buildSettingsCard(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            subtitle: 'Update your login password',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                  const WardenPasswordResetScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1, color: borderColor),
          _buildSettingsTile(
            icon: Icons.help_outline_rounded,
            title: 'Help and Support',
            subtitle: 'Get help with your account',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                  const WardenHelpSupportScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 6,
      ),
      leading: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primaryBlue.withValues(alpha: 0.16),
              primaryBlue.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: primaryBlue, size: 23),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: const TextStyle(
            color: secondaryTextColor,
            fontSize: 12,
          ),
        ),
      ),
      trailing: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: secondaryTextColor,
          size: 14,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: _showLogoutDialog,
        icon: const Icon(Icons.logout_rounded),
        label: const Text(
          'Logout',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFDC2626),
          side: const BorderSide(color: Color(0xFFFECACA)),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Future<void> _showLogoutDialog() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout from your account?',
            style: TextStyle(
              color: secondaryTextColor,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: secondaryTextColor),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && mounted) {
      _showMessage(
        'Connect logout to your authentication flow.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: primaryBlue,
        ),
      );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: borderColor),
      boxShadow: [
        BoxShadow(
          color: primaryBlue.withValues(alpha: 0.07),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  static const Color primaryBlue = Color(0xFF06498E);
  static const Color textColor = Color(0xFF1E3A5F);
  static const Color secondaryTextColor = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryBlue.withValues(alpha: 0.16),
                  primaryBlue.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: primaryBlue, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: secondaryTextColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDivider extends StatelessWidget {
  const _ProfileDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      color: Color(0xFFE2E8F0),
    );
  }
}