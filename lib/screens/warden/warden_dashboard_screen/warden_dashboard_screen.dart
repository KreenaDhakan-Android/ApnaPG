import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/widgets/warden_bottom_nav.dart';

import 'package:apna_pg/screens/warden/warden_residents_screen/warden_residents_screen.dart';
import 'package:apna_pg/screens/warden/warden_payments_screen/warden_payments_screen.dart';
import 'package:apna_pg/screens/warden/warden_notification_screen/warden_notification_screen.dart';
import 'package:apna_pg/screens/warden/warden_complaints_screen/warden_complaints_screen.dart';
import 'package:apna_pg/screens/warden/warden_visitor_screen/warden_visitor_screen.dart';
import 'package:apna_pg/screens/warden/warden_notices_screen/warden_notices_screen.dart';
import 'package:apna_pg/screens/warden/warden_profile_screen/warden_profile_screen.dart';
import 'package:apna_pg/screens/warden/warden_all_activities_screen/warden_all_activities_screen.dart';

class WardenDashboardScreen extends StatefulWidget {
  const WardenDashboardScreen({super.key});

  @override
  State<WardenDashboardScreen> createState() =>
      _WardenDashboardScreenState();
}

class _WardenDashboardScreenState extends State<WardenDashboardScreen> {
  int selectedIndex = 0;

  void _onNavItemSelected(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          WardenDashboardContent(
            onNavigate: _onNavItemSelected,
          ),
          const WardenResidentsScreen(),
          const WardenComplaintsScreen(),
          const WardenPaymentsScreen(),
          WardenProfileScreen(
            onBack: () => _onNavItemSelected(0),
          ),
        ],
      ),
      bottomNavigationBar: WardenBottomNav(
        selectedIndex: selectedIndex,
        onItemSelected: _onNavItemSelected,
      ),
    );
  }
}

class WardenDashboardContent extends StatefulWidget {
  final Function(int) onNavigate;

  const WardenDashboardContent({
    super.key,
    required this.onNavigate,
  });

  @override
  State<WardenDashboardContent> createState() =>
      _WardenDashboardContentState();
}

class _WardenDashboardContentState
    extends State<WardenDashboardContent> {
  // DASHBOARD STATISTICS
  int totalResidents = 0;
  int totalRooms = 0;
  int pendingComplaints = 0;
  int totalBeds = 0;
  int pgId = 0;

  bool isLoading = true;
  String? errorMessage;

  // RECENT ACTIVITIES (from API)
  List<Map<String, dynamic>> recentActivities = [];
  bool isActivitiesLoading = true;
  String? activitiesError;

  // LOAD DASHBOARD DATA
  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _loadRecentActivities();
  }

  Future<void> _loadDashboardData() async {
    try {
      final response = await ApiService.getWardenDashboard();

      debugPrint('========== WARDEN DASHBOARD API ==========');
      debugPrint('FULL RESPONSE: $response');
      debugPrint('BEDS DATA: ${response['data']['beds']}');
      debugPrint('TOTAL BEDS: ${response['data']['beds']['total_beds']}');
      debugPrint('==========================================');

      final data = response['data'];

      if (data == null || data is! Map<String, dynamic>) {
        throw Exception('Invalid dashboard data received');
      }

      debugPrint('DASHBOARD DATA KEYS: ${data.keys.toList()}');

      if (!mounted) return;

      setState(() {
        pgId = int.tryParse(
          (data['pg_id'] ??
              data['pg']?['pg_id'] ??
              data['pg']?['id'])
              ?.toString() ??
              '',
        ) ??
            0;

        totalResidents =
            int.tryParse(data['residents']['total_residents'].toString()) ??
                0;

        totalRooms =
            int.tryParse(data['rooms']['total_rooms'].toString()) ?? 0;

        pendingComplaints =
            int.tryParse(data['complaints']['pending'].toString()) ?? 0;

        totalBeds =
            int.tryParse(data['beds']['total_beds'].toString()) ?? 0;

        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // LOAD RECENT ACTIVITIES
  Future<void> _loadRecentActivities() async {
    if (!mounted) return;

    setState(() {
      isActivitiesLoading = true;
      activitiesError = null;
    });

    try {
      final response = await ApiService.getWardenRecentActivities();

      final data = response['data'];

      if (data == null || data is! List) {
        throw Exception('Invalid recent activities data received');
      }

      if (!mounted) return;

      setState(() {
        recentActivities = data
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        isActivitiesLoading = false;
        activitiesError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isActivitiesLoading = false;
        activitiesError = e.toString();
      });
    }
  }

  // ACTIVITY ICON / COLOR BY TYPE
  IconData _activityIcon(String? type) {
    switch (type) {
      case 'resident':
        return Icons.person_add_alt_1_rounded;
      case 'complaint':
        return Icons.report_problem_rounded;
      case 'visitor':
        return Icons.badge_rounded;
      case 'notice':
        return Icons.campaign_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _activityColor(String? type) {
    switch (type) {
      case 'resident':
        return Colors.green;
      case 'complaint':
        return Colors.orange;
      case 'visitor':
        return Colors.blue;
      case 'notice':
        return Colors.purple;
      default:
        return AppColors.primaryBlue;
    }
  }

  // TIME FORMAT (10:30 AM / Yesterday / 12 Nov)
  String _formatActivityTime(dynamic value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');

    if (parsed == null) return '';

    final dateTime = parsed.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final difference = today.difference(day).inDays;

    if (difference == 0) {
      final hour12 =
      dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';

      return '$hour12:$minute $period';
    }

    if (difference == 1) return 'Yesterday';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${dateTime.day} ${months[dateTime.month - 1]}';
  }

  // NAVIGATION
  void _navigateToScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
      ),
    );
  }

  // OPEN NOTIFICATIONS
  void _openNotifications() {
    if (pgId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait, loading PG details...'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WardenNotificationScreen(
          pgId: pgId,
        ),
      ),
    );
  }

  // QUICK ACTION NAVIGATION
  void _onQuickAction(String action) {
    switch (action) {
      case 'Residents':
        widget.onNavigate(1);
        break;

      case 'Complaints':
        widget.onNavigate(2);
        break;

      case 'Visitors':
        _navigateToScreen(const WardenVisitorScreen());
        break;

      case 'Notices':
        if (pgId <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please wait, loading PG details...'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }

        _navigateToScreen(WardenNoticesScreen(pgId: pgId));
        break;

      case 'All activities':
        _navigateToScreen(const WardenAllActivitiesScreen());
        break;

      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$action screen will be available soon.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              _buildHeader(),

              const SizedBox(height: 18),

              // WELCOME CARD
              _buildWelcomeCard(),

              const SizedBox(height: 26),

              // OVERVIEW TITLE
              _buildSectionTitle(
                title: 'PG Overview',
                subtitle: 'Your assigned PG at a glance',
              ),

              const SizedBox(height: 15),

              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 30,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Unable to load dashboard statistics',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11),
                      ),
                      TextButton(
                        onPressed: _loadDashboardData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    Row(
                      children: [
                        _buildStatCard(
                          title: 'Total Residents',
                          value: totalResidents.toString(),
                          icon: Icons.people_alt_rounded,
                          color: AppColors.primaryBlue,
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          title: 'Total Rooms',
                          value: totalRooms.toString(),
                          icon: Icons.meeting_room_rounded,
                          color: Colors.teal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatCard(
                          title: 'Pending Complaints',
                          value: pendingComplaints.toString(),
                          icon: Icons.report_problem_rounded,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          title: 'Total Beds',
                          value: totalBeds.toString(),
                          icon: Icons.bed_rounded,
                          color: Colors.purple,
                        ),
                      ],
                    ),
                  ],
                ),

              const SizedBox(height: 30),

              // QUICK ACTIONS
              _buildSectionTitle(
                title: 'Quick Actions',
                subtitle: 'Manage your daily PG activities',
              ),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildQuickAction(
                      title: 'Residents',
                      description: 'Manage PG residents',
                      icon: Icons.people_alt_rounded,
                      color: AppColors.primaryBlue,
                      onTap: () => _onQuickAction('Residents'),
                    ),
                    const Divider(
                      height: 1,
                      indent: 74,
                      endIndent: 12,
                    ),
                    _buildQuickAction(
                      title: 'Complaints',
                      description: 'View and resolve complaints',
                      icon: Icons.assignment_rounded,
                      color: Colors.orange,
                      onTap: () => _onQuickAction('Complaints'),
                    ),
                    const Divider(
                      height: 1,
                      indent: 74,
                      endIndent: 12,
                    ),
                    _buildQuickAction(
                      title: 'Visitors',
                      description: 'Track visitor entries',
                      icon: Icons.badge_rounded,
                      color: Colors.teal,
                      onTap: () => _onQuickAction('Visitors'),
                    ),
                    const Divider(
                      height: 1,
                      indent: 74,
                      endIndent: 12,
                    ),
                    _buildQuickAction(
                      title: 'Notices',
                      description: 'View PG notices',
                      icon: Icons.campaign_rounded,
                      color: Colors.purple,
                      onTap: () => _onQuickAction('Notices'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // RECENT ACTIVITIES HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildSectionTitle(
                      title: 'Recent Activities',
                      subtitle: 'Latest updates from your PG',
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _onQuickAction('All activities');
                    },
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // RECENT ACTIVITIES LIST
              _buildRecentActivities(),
            ],
          ),
        ),
      ),
    );
  }

  // ICON BOX
  Widget _iconBox({
    required IconData icon,
    required Color color,
    required Color background,
    double size = 46,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        icon,
        color: color,
        size: size * 0.52,
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'APNAPG',
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Warden Dashboard',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _openNotifications,
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Icon(
                Icons.notifications_none_rounded,
                color: AppColors.textPrimary,
                size: 25,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // WELCOME CARD
  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryBlue,
            AppColors.darkBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.07),
                ),
              ),
            ),
            Positioned(
              right: 40,
              bottom: -45,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.waving_hand_rounded,
                          color: Color(0xFFFFD166),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Hello, Warden!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Manage your assigned PG and keep everything running smoothly.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: Colors.white,
                          size: 15,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Warden Access',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

  // SECTION TITLE
  Widget _buildSectionTitle({
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(10),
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
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // STATISTICS CARD
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: color.withOpacity(0.14),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.30),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
                Icon(
                  Icons.trending_up_rounded,
                  size: 18,
                  color: color.withOpacity(0.55),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 30,
                height: 1,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // QUICK ACTION ROW
  Widget _buildQuickAction({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          child: Row(
            children: [
              _iconBox(
                icon: icon,
                color: color,
                background: color.withOpacity(0.10),
                size: 48,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // RECENT ACTIVITIES
  Widget _buildRecentActivities() {
    Widget content;

    if (isActivitiesLoading) {
      content = const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: CircularProgressIndicator(),
        ),
      );
    } else if (activitiesError != null) {
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 28,
            ),
            const SizedBox(height: 8),
            const Text(
              'Unable to load recent activities',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              activitiesError!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
            TextButton(
              onPressed: _loadRecentActivities,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else if (recentActivities.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.symmetric(vertical: 25),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.history_rounded,
                color: AppColors.textLight,
                size: 30,
              ),
              SizedBox(height: 8),
              Text(
                'No recent activities yet',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      final visibleActivities = recentActivities.take(4).toList();

      content = ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: visibleActivities.length,
        separatorBuilder: (context, index) {
          return Divider(
            height: 1,
            color: AppColors.divider.withOpacity(0.7),
          );
        },
        itemBuilder: (context, index) {
          final activity = visibleActivities[index];
          final type = activity['type']?.toString();
          final color = _activityColor(type);
          final String time =
          _formatActivityTime(activity['created_at']);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                _iconBox(
                  icon: _activityIcon(type),
                  color: color,
                  background: color.withOpacity(0.10),
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity['title']?.toString() ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activity['subtitle']?.toString() ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (time.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      time,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: content,
    );
  }
}