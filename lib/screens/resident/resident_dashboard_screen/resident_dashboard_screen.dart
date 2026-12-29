import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:apna_pg/core/constants/api_config.dart';
import 'package:apna_pg/core/network/auth_storage.dart';
import 'package:apna_pg/widgets/resident_bottom_nav.dart';
import 'package:apna_pg/screens/resident/resident_complaint_screen/my_complaints_screen.dart';
import 'package:apna_pg/screens/resident/resident_room_screen/resident_room_screen.dart';
import 'package:apna_pg/screens/resident/resident_payment_screen/resident_payment_screen.dart';
import 'package:apna_pg/screens/resident/resident_profile_screen/resident_profile_screen.dart';
import 'package:apna_pg/screens/resident/resident_help_support_screen/resident_help_support_screen.dart';
import 'package:apna_pg/screens/resident/resident_notice_screen/resident_notice_screen.dart';
import 'package:apna_pg/screens/resident/resident_complaint_screen/resident_complaint_screen.dart';
import 'package:apna_pg/screens/resident/resident_notification_screen/resident_notification_screen.dart';

class ResidentDashboardScreen extends StatefulWidget {
  const ResidentDashboardScreen({super.key});

  @override
  State<ResidentDashboardScreen> createState() =>
      _ResidentDashboardScreenState();
}

class _ResidentDashboardScreenState extends State<ResidentDashboardScreen> {
  static const Color primaryBlue = Color(0xFF06498E);
  static const Color darkBlue = Color(0xFF043F84);
  static const Color backgroundColor = Color(0xFFF5F9FF);
  static const Color textColor = Color(0xFF1E3A5F);
  static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  int _selectedIndex = 0;

  bool _isLoading = true;

  String _residentName = 'Resident!';
  String _photoPath = '';
  String _pgName = 'ApnaPG Residence';
  String _pgAddress = 'Your registered PG address';
  String _roomNumber = 'Not assigned';

  int? _pgId;

  // Rent details from backend
  String _rentStatus = 'pending';
  double _monthlyRent = 0;
  double _totalPaid = 0;
  double _remainingAmount = 0;

  // Complaint details from backend
  int _pendingComplaints = 0;
  int _inProgressComplaints = 0;

  @override
  void initState() {
    super.initState();
    _loadResidentDashboard();
  }

  Future<void> _loadResidentDashboard() async {
    try {
      final token = await AuthStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception(
          'Authentication token not found. Please login again.',
        );
      }

      final response = await http
          .get(
        Uri.parse(
          '${ApiConfig.baseUrl}residents/get_resident_dashboard.php',
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      )
          .timeout(const Duration(seconds: 20));

      final decodedResponse = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message'] ?? 'Unable to load resident details.',
        );
      }

      final data = decodedResponse['data'];

      if (data == null) {
        throw Exception('Resident dashboard data not found.');
      }

      final resident = data['resident'] ?? {};
      final pg = data['pg'] ?? {};
      final room = data['room'] ?? {};

      final rent = data['rent'] ?? {};
      final complaints = data['complaints'] ?? {};

      debugPrint('Resident PG Data: $pg');
      debugPrint('PG ID from API: ${pg['pg_id']}');
      debugPrint('Rent Data: $rent');
      debugPrint('Complaints Data: $complaints');

      if (!mounted) return;

      setState(() {
        _residentName = (resident['full_name'] ?? 'Resident').toString();
        _photoPath = (resident['photo_path'] ?? '').toString();

        _pgName = (pg['pg_name'] ?? 'ApnaPG Residence').toString();
        _pgId = int.tryParse(pg['pg_id'].toString());

        final addressParts = [
          pg['address'],
          pg['city'],
          pg['state'],
        ]
            .where(
              (part) =>
          part != null && part.toString().trim().isNotEmpty,
        )
            .map((part) => part.toString().trim())
            .toList();

        _pgAddress = addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Your registered PG address';

        _roomNumber = (room['room_number'] ?? 'Not assigned').toString();

        // Rent details
        _rentStatus = (rent['payment_status'] ?? 'pending').toString();

        _monthlyRent =
            double.tryParse(rent['monthly_rent']?.toString() ?? '0') ?? 0;

        _totalPaid =
            double.tryParse(rent['total_paid']?.toString() ?? '0') ?? 0;

        _remainingAmount =
            double.tryParse(rent['remaining_amount']?.toString() ?? '0') ??
                0;

        // Complaint details
        _pendingComplaints =
            int.tryParse(complaints['pending']?.toString() ?? '0') ?? 0;

        _inProgressComplaints =
            int.tryParse(complaints['in_progress']?.toString() ?? '0') ?? 0;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      debugPrint('Resident dashboard error: $e');
    }
  }

  String? get _profileImageUrl {
    if (_photoPath.trim().isEmpty) return null;

    final path = _photoPath.trim();

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final normalizedPath =
    path.startsWith('/') ? path.substring(1) : path;

    return '${ApiConfig.baseUrl}$normalizedPath';
  }

  void _handleNavigation(int index) {
    if (index < 0 || index > 3) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: _selectedIndex == 0
          ? _buildDashboardBody()
          : _selectedIndex == 1
          ? const ResidentRoomScreen()
          : _selectedIndex == 2
          ? const ResidentPaymentScreen()
          : const ResidentProfileScreen(),
      bottomNavigationBar: ResidentBottomNav(
        currentIndex: _selectedIndex,
        onTap: _handleNavigation,
      ),
    );
  }

  // Soft fade and slide-up entrance animation for each section
  Widget _animated({
    required int order,
    required Widget child,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (order * 90)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildDashboardBody() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFF5F9FF),
            Color(0xFFF8FAFC),
            Color(0xFFEAF3FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -65,
            right: -55,
            child: _buildDecorativeCircle(190),
          ),
          Positioned(
            top: 150,
            left: -70,
            child: _buildDecorativeCircle(110),
          ),
          Positioned(
            top: 390,
            left: -95,
            child: _buildDecorativeCircle(170),
          ),
          Positioned(
            bottom: 60,
            right: -70,
            child: _buildDecorativeCircle(150),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _animated(
                    order: 0,
                    child: _buildTopBar(),
                  ),
                  const SizedBox(height: 28),
                  _animated(
                    order: 1,
                    child: _buildWelcomeSection(),
                  ),
                  const SizedBox(height: 22),
                  _animated(
                    order: 2,
                    child: _buildPgCard(),
                  ),
                  const SizedBox(height: 26),
                  _animated(
                    order: 3,
                    child: _buildSectionTitle(
                      'Your Overview',
                      'Check your PG details',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _animated(
                    order: 3,
                    child: _buildOverviewCards(),
                  ),
                  const SizedBox(height: 28),
                  _animated(
                    order: 4,
                    child: _buildSectionTitle(
                      'Quick Actions',
                      'What would you like to do?',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _animated(
                    order: 4,
                    child: _buildQuickActions(),
                  ),
                  const SizedBox(height: 28),
                  _animated(
                    order: 5,
                    child: _buildSectionTitle(
                      'Latest Updates',
                      'Important information for you',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _animated(
                    order: 5,
                    child: _buildNoticeCard(),
                  ),
                  const SizedBox(height: 12),
                  _animated(
                    order: 6,
                    child: _buildHelpCard(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecorativeCircle(double size) {
    return IgnorePointer(
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              primaryBlue.withValues(alpha: 0.075),
              primaryBlue.withValues(alpha: 0.015),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          height: 50,
          width: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryBlue, darkBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.apartment_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'APNAPG',
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Resident Portal',
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.07),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            onPressed: () {
              if (_pgId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'PG details are not available. Please try again.',
                    ),
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ResidentNotificationScreen(
                    pgId: _pgId!,
                  ),
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: primaryBlue,
            ),
            tooltip: 'Notifications',
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back,',
                style: TextStyle(
                  fontSize: 16,
                  color: secondaryTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [textColor, primaryBlue],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ).createShader(bounds),
                child: Text(
                  _isLoading ? 'Resident!' : _residentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 31,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Manage your stay with ease.',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryTextColor.withValues(alpha: 0.95),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF5B9BE8), primaryBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            height: 66,
            width: 66,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color(0xFFEAF3FF),
                  Color(0xFFDCEBFF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ClipOval(
              child: _profileImageUrl != null
                  ? Image.network(
                _profileImageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.person_rounded,
                    size: 38,
                    color: primaryBlue,
                  );
                },
              )
                  : const Icon(
                Icons.person_rounded,
                size: 38,
                color: primaryBlue,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPgCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [primaryBlue, darkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.30),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -34,
              top: -40,
              child: Container(
                height: 135,
                width: 135,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: 40,
              bottom: -48,
              child: Container(
                height: 95,
                width: 95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Icon(
                          Icons.apartment_rounded,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'YOUR PG',
                              style: TextStyle(
                                color: Color(0xFFD5E7FF),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _pgName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 34,
                        width: 34,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          color: Color(0xFFB9F6CA),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.20),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.meeting_room_outlined,
                        color: Color(0xFFD5E7FF),
                        size: 21,
                      ),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text(
                          'Room Number',
                          style: TextStyle(
                            color: Color(0xFFD5E7FF),
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Text(
                          _roomNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Color(0xFFD5E7FF),
                        size: 21,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          _pgAddress,
                          style: const TextStyle(
                            color: Color(0xFFD5E7FF),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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
              colors: [primaryBlue, Color(0xFF5B9BE8)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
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
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCards() {
    String rentValue;
    String rentSubtitle;
    Color rentIconColor;
    Color rentIconBackground;
    Color rentStatusColor;

    if (_isLoading) {
      rentValue = 'Loading...';
      rentSubtitle = 'Fetching rent details';
      rentIconColor = const Color(0xFFE58A00);
      rentIconBackground = const Color(0xFFFFF0D5);
      rentStatusColor = const Color(0xFFB76A00);
    } else {
      switch (_rentStatus.toLowerCase()) {
        case 'paid':
          rentValue = 'Paid';
          rentSubtitle = 'Paid in full this month';
          rentIconColor = const Color(0xFF16835D);
          rentIconBackground = const Color(0xFFDDF7EA);
          rentStatusColor = const Color(0xFF16835D);
          break;

        case 'partially_paid':
          rentValue = 'Partially Paid';
          rentSubtitle =
          '₹${_remainingAmount.toStringAsFixed(0)} remaining';
          rentIconColor = const Color(0xFFE58A00);
          rentIconBackground = const Color(0xFFFFF0D5);
          rentStatusColor = const Color(0xFFB76A00);
          break;

        case 'not_applicable':
          rentValue = 'N/A';
          rentSubtitle = 'Rent not applicable';
          rentIconColor = secondaryTextColor;
          rentIconBackground = const Color(0xFFF1F5F9);
          rentStatusColor = secondaryTextColor;
          break;

        case 'pending':
        default:
          rentValue = 'Pending';
          rentSubtitle =
          '₹${_remainingAmount.toStringAsFixed(0)} due this month';
          rentIconColor = const Color(0xFFE58A00);
          rentIconBackground = const Color(0xFFFFF0D5);
          rentStatusColor = const Color(0xFFB76A00);
          break;
      }
    }

    final int activeComplaints =
        _pendingComplaints + _inProgressComplaints;

    final String complaintSubtitle = activeComplaints == 0
        ? 'No open complaints'
        : '$_pendingComplaints pending • $_inProgressComplaints in progress';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _overviewCard(
            title: 'Rent Status',
            value: rentValue,
            subtitle: rentSubtitle,
            icon: Icons.currency_rupee_rounded,
            iconColor: rentIconColor,
            iconBackground: rentIconBackground,
            statusColor: rentStatusColor,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: _overviewCard(
            title: 'Complaints',
            value: _isLoading ? 'Loading...' : '$activeComplaints Active',
            subtitle: _isLoading
                ? 'Fetching complaints'
                : complaintSubtitle,
            icon: Icons.support_agent_rounded,
            iconColor: const Color(0xFF16835D),
            iconBackground: const Color(0xFFDDF7EA),
            statusColor: const Color(0xFF16835D),
          ),
        ),
      ],
    );
  }

  Widget _overviewCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required Color statusColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -24,
              top: -24,
              child: Container(
                height: 82,
                width: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconBackground.withValues(alpha: 0.75),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: iconColor.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 23,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: secondaryTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 10,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: [
        _quickAction(
          title: 'My Room',
          subtitle: 'View room details',
          icon: Icons.bedroom_parent_outlined,
          accent: primaryBlue,
          onTap: () {
            setState(() {
              _selectedIndex = 1;
            });
          },
        ),
        _quickAction(
          title: 'Payments',
          subtitle: 'Rent and history',
          icon: Icons.account_balance_wallet_outlined,
          accent: const Color(0xFF16835D),
          onTap: () {
            setState(() {
              _selectedIndex = 2;
            });
          },
        ),
        _quickAction(
          title: 'Complaints',
          subtitle: 'Report an issue',
          icon: Icons.build_outlined,
          accent: const Color(0xFFE58A00),
          onTap: () {
            if (_pgId == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'PG details are not available. Please try again.',
                  ),
                ),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ResidentComplaintScreen(
                  pgId: _pgId!,
                ),
              ),
            );
          },
        ),
        _quickAction(
          title: 'Notices',
          subtitle: 'Updates from owner',
          icon: Icons.campaign_outlined,
          accent: const Color(0xFF7C3AED),
          onTap: () {
            if (_pgId == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'PG details are not available. Please try again.',
                  ),
                ),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ResidentNoticeScreen(
                  pgId: _pgId!,
                ),
              ),
            );
          },
        ),
        _quickAction(
          title: 'My Complaints',
          subtitle: 'Track complaint status',
          icon: Icons.assignment_outlined,
          accent: primaryBlue,
          onTap: () {
            if (_pgId == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'PG details are not available. Please try again.',
                  ),
                ),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MyComplaintsScreen(
                  pgId: _pgId!,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _quickAction({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: accent.withValues(alpha: 0.10),
        highlightColor: accent.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.09),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accent,
                      accent.withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 23,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: secondaryTextColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: accent.withValues(alpha: 0.65),
                size: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 5,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryBlue, Color(0xFF5B9BE8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFEAF3FF),
                              Color(0xFFDCEBFF),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: primaryBlue.withValues(alpha: 0.12),
                          ),
                        ),
                        child: const Icon(
                          Icons.campaign_rounded,
                          color: primaryBlue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Stay Updated',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'New notices and announcements from your PG owner will appear here.',
                              style: TextStyle(
                                color: secondaryTextColor,
                                fontSize: 12,
                                height: 1.5,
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
      ),
    );
  }

  Widget _buildHelpCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFEAF3FF),
            Color(0xFFF3F8FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFD5E7FF),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: primaryBlue,
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Help?',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Contact your PG owner for assistance.',
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.circular(13),
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const ResidentHelpSupportScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}