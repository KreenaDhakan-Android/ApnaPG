
import 'package:flutter/material.dart';
import 'package:apna_pg/core/network/api_service.dart';

class ResidentNotificationScreen extends StatefulWidget {
  final int pgId;

  const ResidentNotificationScreen({
    super.key,
    required this.pgId,
  });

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

  List<Map<String, dynamic>> notifications = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // Fetch notifications from PHP API
  Future<void> _loadNotifications() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await ApiService.getAllNotifications(
        pgId: widget.pgId,
      );

      final data = response['data'];

      if (data == null) {
        throw Exception('Notification data not found.');
      }

      final List<dynamic> notificationList =
          data['notifications'] ?? [];

      final List<Map<String, dynamic>> loadedNotifications =
      notificationList.map((item) {
        final notification = Map<String, dynamic>.from(item);

        final type =
        (notification['type'] ?? 'system').toString();

        final readValue = notification['is_read'];

        final bool isRead =
            readValue == 1 ||
                readValue == true ||
                readValue.toString() == '1';

        return {
          'id': int.tryParse(
            notification['id']?.toString() ?? '',
          ) ??
              0,
          'title': (notification['title'] ?? '').toString(),
          'message': (notification['message'] ?? '').toString(),
          'time': _formatNotificationTime(
            notification['created_at']?.toString() ?? '',
          ),
          'icon': _getNotificationIcon(type),
          'color': _getNotificationColor(type),
          'isRead': isRead,
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        notifications = loadedNotifications;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  // Get notification icon according to type
  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
        return Icons.payment_rounded;

      case 'notice':
        return Icons.campaign_outlined;

      case 'complaint':
        return Icons.build_outlined;

      default:
        return Icons.home_work_outlined;
    }
  }

  // Get notification color according to type
  Color _getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
        return const Color(0xFF2563EB);

      case 'notice':
        return const Color(0xFFD97706);

      case 'complaint':
        return const Color(0xFF7C3AED);

      default:
        return primaryBlue;
    }
  }

  // Convert database date into readable time
  String _formatNotificationTime(String dateString) {
    if (dateString.isEmpty) return '';

    final date = DateTime.tryParse(dateString)?.toLocal();

    if (date == null) return '';

    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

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

  // Mark individual notification as read
  Future<void> markAsRead(int index) async {
    if (index < 0 || index >= notifications.length) return;

    if (notifications[index]['isRead'] == true) return;

    final notificationId = notifications[index]['id'] as int;

    try {
      await ApiService.markNotificationAsRead(
        pgId: widget.pgId,
        notificationId: notificationId,
      );

      if (!mounted) return;

      setState(() {
        notifications[index]['isRead'] = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to mark notification as read: $e'),
        ),
      );
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;

    try {
      await ApiService.markAllNotificationsAsRead(
        pgId: widget.pgId,
      );

      if (!mounted) return;

      setState(() {
        for (final notification in notifications) {
          notification['isRead'] = true;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to mark all notifications as read: $e'),
        ),
      );
    }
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
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: primaryBlue,
          ),
        )
            : _errorMessage != null
            ? _buildErrorState()
            : Column(
          children: [
            _buildHeader(),
            _buildFilters(),
            Expanded(
              child: filteredNotifications.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  25,
                ),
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

  // Error state with retry button
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: primaryBlue,
              size: 48,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to load notifications',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: secondaryTextColor,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _loadNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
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
