
import 'package:flutter/material.dart';

class WebSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const WebSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final Color primaryBlue = const Color(0xFF06498E);

  final List<Map<String, dynamic>> menuItems = const [
    {'title': 'Dashboard', 'icon': Icons.dashboard_outlined},
    {'title': 'PG Management', 'icon': Icons.apartment_outlined},
    {'title': 'Rooms', 'icon': Icons.meeting_room_outlined},
    {'title': 'Residents', 'icon': Icons.people_outline},
    {'title': 'Payments', 'icon': Icons.account_balance_wallet_outlined},
    {'title': 'Wardens', 'icon': Icons.supervisor_account_outlined},
    {'title': 'Complaints', 'icon': Icons.report_problem_outlined},
    {'title': 'Expenses', 'icon': Icons.receipt_long_outlined},
    {'title': 'Notices', 'icon': Icons.campaign_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.apartment_rounded,
                color: primaryBlue,
                size: 35,
              ),
              const SizedBox(width: 10),
              Text(
                'ApnaPG',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 35),

          Expanded(
            child: ListView.builder(
              itemCount: menuItems.length,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemBuilder: (context, index) {
                final item = menuItems[index];
                final isSelected = selectedIndex == index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    selected: isSelected,
                    selectedTileColor: const Color(0xFFEAF3FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    leading: Icon(
                      item['icon'],
                      color: isSelected
                          ? primaryBlue
                          : Colors.grey,
                    ),
                    title: Text(
                      item['title'],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? primaryBlue
                            : Colors.black87,
                      ),
                    ),
                    onTap: () => onItemSelected(index),
                  ),
                );
              },
            ),
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {},
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }
}
