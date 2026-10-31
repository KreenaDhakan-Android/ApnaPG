
import 'package:flutter/material.dart';

import '../widgets/web_sidebar.dart';
import '../widgets/web_header.dart';
import '../screens/pg_management_screen.dart';
import '../screens/web_dashboard_screen.dart';
import '../screens/room_management_screen.dart';
import '../screens/resident_management_screen.dart';
import '../screens/warden_management_screen.dart';
import '../screens/payment_management_screen.dart';
import '../screens/complaint_management_screen.dart';
import '../screens/expense_management_screen.dart';
import '../screens/notice_management_screen.dart';

class WebDashboardLayout extends StatefulWidget {
  const WebDashboardLayout({super.key});

  @override
  State<WebDashboardLayout> createState() =>
      _WebDashboardLayoutState();
}

class _WebDashboardLayoutState
    extends State<WebDashboardLayout> {

  int selectedIndex = 0;

  final List<String> pageTitles = [
    'Dashboard',
    'PG Management',
    'Rooms',
    'Residents',
    'Payments',
    'Wardens',
    'Complaints',
    'Expenses',
    'Notices',
  ];

  final List<Widget> pages = [
    const WebDashboardScreen(),
    const  PgManagementScreen(),
    const RoomManagementScreen(),
    const ResidentManagementScreen(),
    const PaymentManagementScreen(),
    const WardenManagementScreen(),
    const ComplaintManagementScreen(),
    const ExpenseManagementScreen(),
    const NoticeManagementScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      body: Row(
        children: [
          WebSidebar(
            selectedIndex: selectedIndex,
            onItemSelected: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
          ),

          Expanded(
            child: Column(
              children: [
                WebHeader(
                  title: pageTitles[selectedIndex],
                ),

                Expanded(
                  child: pages[selectedIndex],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$title Screen Coming Soon',
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Color(0xFF06498E),
        ),
      ),
    );
  }
}
