import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // ------------------------------------------------------------
  // NOTIFICATIONS
  // ------------------------------------------------------------

  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'Payment Due',
      'message': 'Rahul Sharma has a pending payment of ₹8,500.',
      'time': '10 min ago',
      'icon': Icons.currency_rupee_rounded,
      'iconColor': Colors.orange,
      'iconBackground': const Color(0xFFFFF3E0),
      'isRead': false,
    },
    {
      'title': 'New Student Added',
      'message': 'A new student has been successfully added to Sunrise PG.',
      'time': '1 hour ago',
      'icon': Icons.person_add_alt_1_rounded,
      'iconColor': Colors.green,
      'iconBackground': const Color(0xFFE8F5E9),
      'isRead': false,
    },
    {
      'title': 'Room Assignment',
      'message': 'Room 204 - Bed 2 has been assigned to Priya Patel.',
      'time': '3 hours ago',
      'icon': Icons.bed_rounded,
      'iconColor': Colors.blue,
      'iconBackground': const Color(0xFFE3F2FD),
      'isRead': false,
    },
    {
      'title': 'New Complaint',
      'message': 'A new complaint has been submitted by Ankit Verma.',
      'time': 'Yesterday',
      'icon': Icons.report_problem_outlined,
      'iconColor': Colors.red,
      'iconBackground': const Color(0xFFFFEBEE),
      'isRead': true,
    },
    {
      'title': 'New Notice',
      'message': 'A new notice has been posted for all PG residents.',
      'time': 'Yesterday',
      'icon': Icons.campaign_outlined,
      'iconColor': Colors.purple,
      'iconBackground': const Color(0xFFF3E5F5),
      'isRead': true,
    },
    {
      'title': 'Document Reminder',
      'message': 'Aadhaar document is pending for Sneha Joshi.',
      'time': '2 days ago',
      'icon': Icons.description_outlined,
      'iconColor': Colors.teal,
      'iconBackground': const Color(0xFFE0F2F1),
      'isRead': true,
    },
  ];

  // ------------------------------------------------------------
  // MARK ALL AS READ
  // ------------------------------------------------------------

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification['isRead'] = true;
      }
    });
  }

  // ------------------------------------------------------------
  // MARK SINGLE NOTIFICATION AS READ
  // ------------------------------------------------------------

  void _markAsRead(int index) {
    if (_notifications[index]['isRead'] == true) {
      return;
    }

    setState(() {
      _notifications[index]['isRead'] = true;
    });
  }

  // ------------------------------------------------------------
  // DELETE NOTIFICATION
  // ------------------------------------------------------------

  void _deleteNotification(int index) {
    final deletedNotification = _notifications[index];

    setState(() {
      _notifications.removeAt(index);
    });

    final messenger = ScaffoldMessenger.of(context);

    messenger.removeCurrentSnackBar();
    messenger.clearSnackBars();

    messenger.showSnackBar(
      SnackBar(
        content: const Text('Notification deleted'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        persist: false,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            messenger.removeCurrentSnackBar();
            messenger.clearSnackBars();

            if (!mounted) {
              return;
            }

            setState(() {
              if (index <= _notifications.length) {
                _notifications.insert(index, deletedNotification);
              } else {
                _notifications.add(deletedNotification);
              }
            });
          },
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // UNREAD COUNT
  // ------------------------------------------------------------

  int get _unreadCount {
    return _notifications
        .where((notification) => notification['isRead'] == false)
        .length;
  }

  // ------------------------------------------------------------
  // NOTIFICATION CARD
  // ------------------------------------------------------------

  Widget _notificationCard({
    required Map<String, dynamic> notification,
    required int index,
  }) {
    final bool isRead = notification['isRead'] == true;

    return Dismissible(
      key: ValueKey('${notification['title']}_${notification['time']}_$index'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        _deleteNotification(index);
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      child: GestureDetector(
        onTap: () {
          _markAsRead(index);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isRead ? AppColors.surface : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isRead
                  ? AppColors.border
                  : AppColors.primaryBlue.withOpacity(0.18),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------
              // ICON
              // ------------------------------------------------

              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: notification['iconBackground'],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  notification['icon'],
                  size: 21,
                  color: notification['iconColor'],
                ),
              ),

              const SizedBox(width: 12),

              // ------------------------------------------------
              // CONTENT
              // ------------------------------------------------
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification['title'],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 5, left: 8),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      notification['message'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      notification['time'],
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF9A9A9A),
                      ),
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

  // ------------------------------------------------------------
  // EMPTY STATE
  // ------------------------------------------------------------

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 40,
                color: AppColors.primaryBlue,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'No Notifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'You are all caught up. New notifications will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ----------------------------------------------------------
      // APP BAR
      // ----------------------------------------------------------
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),

      // ----------------------------------------------------------
      // BODY
      // ----------------------------------------------------------
      body: _notifications.isEmpty
          ? _emptyState()
          : Column(
              children: [
                // ------------------------------------------------
                // NOTIFICATION SUMMARY
                // ------------------------------------------------

                Container(
                  width: double.infinity,
                  color: AppColors.surface,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: Row(
                    children: [
                      const Text(
                        'Recent Notifications',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const Spacer(),

                      if (_unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$_unreadCount unread',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // ------------------------------------------------
                // NOTIFICATION LIST
                // ------------------------------------------------
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 25),
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      return _notificationCard(
                        notification: _notifications[index],
                        index: index,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
