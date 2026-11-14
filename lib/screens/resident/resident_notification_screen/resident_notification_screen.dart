
import 'package:flutter/material.dart';

class ResidentNotificationScreen extends StatefulWidget {
  const ResidentNotificationScreen({super.key});

  @override
  State<ResidentNotificationScreen> createState() =>
      _ResidentNotificationScreenState();
}

class _ResidentNotificationScreenState
    extends State<ResidentNotificationScreen> {
  static const Color primaryBlue = Color(0xFF06498E);
  static const Color darkBlue = Color(0xFF043F84);
  static const Color backgroundColor = Color(0xFFF5F9FF);
  static const Color textColor = Color(0xFF1E3A5F);
  static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'Rent Payment Reminder',
      'message':
      'Your monthly rent payment is due soon. Please complete your payment on time.',
      'time': '10 minutes ago',
      'icon': Icons.payment_rounded,
      'color': Color(0xFF2563EB),
      'isRead': false,
    },
    {
      'title': 'Payment Successful',
      'message':
      'Your rent payment has been successfully received. Thank you!',
      'time': '2 hours ago',
      'icon': Icons.check_circle_outline_rounded,
      'color': Color(0xFF16835D),
      'isRead': false,
    },
    {
      'title': 'New Notice',
      'message':
      'Please note that water supply will be unavailable tomorrow from 10 AM to 12 PM.',
      'time': 'Yesterday',
      'icon': Icons.campaign_outlined,
      'color': Color(0xFFD97706),
      'isRead': true,
    },
    {
      'title': 'Complaint Update',
      'message':
      'Your maintenance complaint has been received and is being reviewed.',
      'time': '2 days ago',
      'icon': Icons.build_outlined,
      'color': Color(0xFF7C3AED),
      'isRead': true,
    },
    {
      'title': 'Welcome to ApnaPG',
      'message':
      'Welcome! We are happy to have you as a resident. Enjoy your stay.',
      'time': '5 days ago',
      'icon': Icons.home_work_outlined,
      'color': primaryBlue,
      'isRead': true,
    },
  ];

  int get unreadCount =>
      notifications.where((item) => item['isRead'] == false).length;

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == 'Unread') {
      return notifications
          .where((item) => item['isRead'] == false)
          .toList();
    }

    return notifications;
  }

  void markAsRead(int index) {
    setState(() {
      notifications[index]['isRead'] = true;
    });
  }

  void markAllAsRead() {
    setState(() {
      for (final notification in notifications) {
        notification['isRead'] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: primaryBlue,
          ),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: textColor,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildHeader(),
            _buildFilters(),
            Expanded(
              child: filteredNotifications.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
                itemCount: filteredNotifications.length,
                itemBuilder: (context, index) {
                  final notification =
                  filteredNotifications[index];

                  final originalIndex =
                  notifications.indexOf(notification);

                  return _buildNotificationCard(
                    notification,
                    originalIndex,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stay Updated',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  unreadCount == 0
                      ? 'You are all caught up!'
                      : 'You have $unreadCount unread notifications.',
                  style: const TextStyle(
                    color: secondaryTextColor,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (unreadCount > 0)
            TextButton(
              onPressed: markAllAsRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          _buildFilterChip('All'),
          const SizedBox(width: 10),
          _buildFilterChip('Unread'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filter) {
    final isSelected = selectedFilter == filter;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = filter;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? primaryBlue : borderColor,
          ),
        ),
        child: Text(
          filter,
          style: TextStyle(
            color: isSelected ? Colors.white : secondaryTextColor,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
      Map<String, dynamic> notification,
      int index,
      ) {
    final bool isRead = notification['isRead'] as bool;

    return GestureDetector(
      onTap: () {
        if (!isRead) {
          markAsRead(index);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFEAF3FF),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: isRead ? borderColor : const Color(0xFFD5E7FF),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryBlue.withValues(alpha: 0.035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: (notification['color'] as Color)
                    .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                notification['icon'] as IconData,
                color: notification['color'] as Color,
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification['title'] as String,
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          height: 9,
                          width: 9,
                          margin: const EdgeInsets.only(top: 4),
                          decoration: const BoxDecoration(
                            color: primaryBlue,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    notification['message'] as String,
                    style: const TextStyle(
                      color: secondaryTextColor,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    notification['time'] as String,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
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
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 85,
            width: 85,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: primaryBlue,
              size: 43,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No Notifications',
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'You are all caught up!',
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
