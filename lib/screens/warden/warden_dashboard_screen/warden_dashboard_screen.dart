import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/widgets/warden_bottom_nav.dart';

import 'package:apna_pg/screens/warden/warden_residents_screen/warden_residents_screen.dart';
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
  final int totalResidents = 35;
  final int totalRooms = 20;
  final int pendingComplaints = 4;
  final int todaysVisitors = 6;

  // RECENT ACTIVITIES
  final List<Map<String, dynamic>> recentActivities = [
    {
      'title': 'New resident checked in',
      'subtitle': 'Rahul Sharma - Room 102',
      'time': '10:30 AM',
      'icon': Icons.person_add_alt_1_rounded,
      'color': Colors.green,
    },
    {
      'title': 'New complaint received',
      'subtitle': 'Water leakage - Room 105',
      'time': '09:45 AM',
      'icon': Icons.report_problem_rounded,
      'color': Colors.orange,
    },
    {
      'title': 'Visitor checked out',
      'subtitle': 'Visitor of Amit - Room 201',
      'time': '09:15 AM',
      'icon': Icons.logout_rounded,
      'color': Colors.blue,
    },
    {
      'title': 'Notice published',
      'subtitle': 'Monthly maintenance reminder',
      'time': 'Yesterday',
      'icon': Icons.campaign_rounded,
      'color': Colors.purple,
    },
  ];

  // NAVIGATION
  void _navigateToScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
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
        _navigateToScreen(const WardenNoticesScreen());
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
      backgroundColor: const Color(0xFFF5F9FF),
      body: Container(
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
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                _buildHeader(),

                const SizedBox(height: 25),

                // WELCOME CARD
                _buildWelcomeCard(),

                const SizedBox(height: 25),

                // OVERVIEW TITLE
                _buildSectionTitle(
                  title: 'PG Overview',
                  subtitle: 'Your assigned PG at a glance',
                ),

                const SizedBox(height: 15),

                // STATISTICS GRID
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 13,
                  mainAxisSpacing: 13,
                  childAspectRatio: 1.30,
                  children: [
                    _buildStatCard(
                      title: 'Total Residents',
                      value: totalResidents.toString(),
                      icon: Icons.people_alt_rounded,
                      color: AppColors.primaryBlue,
                      backgroundColor: const Color(0xFFE7F1FF),
                    ),
                    _buildStatCard(
                      title: 'Total Rooms',
                      value: totalRooms.toString(),
                      icon: Icons.meeting_room_rounded,
                      color: Colors.teal,
                      backgroundColor: const Color(0xFFE4F7F4),
                    ),
                    _buildStatCard(
                      title: 'Pending Complaints',
                      value: pendingComplaints.toString(),
                      icon: Icons.report_problem_rounded,
                      color: Colors.orange,
                      backgroundColor: const Color(0xFFFFF2DF),
                    ),
                    _buildStatCard(
                      title: "Today's Visitors",
                      value: todaysVisitors.toString(),
                      icon: Icons.groups_rounded,
                      color: Colors.purple,
                      backgroundColor: const Color(0xFFF1EAFE),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // QUICK ACTIONS
                _buildSectionTitle(
                  title: 'Quick Actions',
                  subtitle: 'Manage your daily PG activities',
                ),

                const SizedBox(height: 15),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 13,
                  mainAxisSpacing: 13,
                  childAspectRatio: 2.35,
                  children: [
                    _buildQuickAction(
                      title: 'Residents',
                      icon: Icons.people_alt_outlined,
                      onTap: () => _onQuickAction('Residents'),
                    ),
                    _buildQuickAction(
                      title: 'Complaints',
                      icon: Icons.assignment_outlined,
                      onTap: () => _onQuickAction('Complaints'),
                    ),
                    _buildQuickAction(
                      title: 'Visitors',
                      icon: Icons.badge_outlined,
                      onTap: () => _onQuickAction('Visitors'),
                    ),
                    _buildQuickAction(
                      title: 'Notices',
                      icon: Icons.campaign_outlined,
                      onTap: () => _onQuickAction('Notices'),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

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

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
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
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Warden Dashboard',
                style: TextStyle(
                  color: AppColors.darkTextBlue,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications will be available soon.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primaryBlue,
              size: 23,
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
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryBlue,
            AppColors.darkBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -20,
            child: Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: -35,
            child: Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.waving_hand_rounded,
                    color: Color(0xFFFFD166),
                    size: 23,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'Hello, Warden!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Text(
                'Manage your assigned PG and keep everything running smoothly.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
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
        ],
      ),
    );
  }

  // SECTION TITLE
  Widget _buildSectionTitle({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.darkTextBlue,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w400,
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
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: AppColors.border.withOpacity(0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 21,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.trending_up_rounded,
                color: AppColors.textLight.withOpacity(0.7),
                size: 17,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.darkTextBlue,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // QUICK ACTION CARD
  Widget _buildQuickAction({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border.withOpacity(0.75),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.035),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F1FF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.darkTextBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textLight,
                size: 13,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // RECENT ACTIVITIES
  Widget _buildRecentActivities() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border.withOpacity(0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recentActivities.length,
        separatorBuilder: (context, index) {
          return Divider(
            height: 1,
            color: AppColors.divider.withOpacity(0.7),
          );
        },
        itemBuilder: (context, index) {
          final activity = recentActivities[index];

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: (activity['color'] as Color).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    activity['icon'] as IconData,
                    color: activity['color'] as Color,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity['title'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.darkTextBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        activity['subtitle'],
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
                const SizedBox(width: 5),
                Text(
                  activity['time'],
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}