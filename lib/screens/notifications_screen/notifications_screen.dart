
import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';

class NotificationsScreen extends StatefulWidget {
  final int pgId;

  const NotificationsScreen({
    super.key,
    required this.pgId,
  });

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // ------------------------------------------------------------
  // NOTIFICATIONS
  // ------------------------------------------------------------

  final List<Map<String, dynamic>> _notifications = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  // ------------------------------------------------------------
  // FETCH NOTIFICATIONS
  // ------------------------------------------------------------

  Future<void> _fetchNotifications() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await ApiService.getAllNotifications(
        pgId: widget.pgId,
      );

      final data = response['data'];

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid notification response');
      }

      final notificationList = data['notifications'];

      if (notificationList is! List) {
        throw Exception('Unable to load notifications');
      }

      final List<Map<String, dynamic>> fetchedNotifications = [];

      for (final item in notificationList) {
        if (item is! Map) {
          continue;
        }

        final notification = Map<String, dynamic>.from(item);

        final type = (notification['type'] ?? 'system')
            .toString()
            .toLowerCase();

        final iconData = _getNotificationStyle(type);

        fetchedNotifications.add({
          'id': int.tryParse(
            notification['id'].toString(),
          ) ??
              0,
          'title': notification['title']?.toString() ?? '',
          'message': notification['message']?.toString() ?? '',
          'type': type,
          'isRead': notification['is_read'].toString() == '1',
          'time': _formatNotificationTime(
            notification['created_at']?.toString(),
          ),
          'iconBackground': iconData['background'],
          'icon': iconData['icon'],
          'iconColor': iconData['color'],
        });
      }

      if (!mounted) return;

      setState(() {
        _notifications
          ..clear()
          ..addAll(fetchedNotifications);

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // ------------------------------------------------------------
  // NOTIFICATION ICON STYLE
  // ------------------------------------------------------------

  Map<String, dynamic> _getNotificationStyle(String type) {
    switch (type) {
      case 'resident':
        return {
          'icon': Icons.person_add_alt_1_rounded,
          'background': const Color(0xFFE8F1FF),
          'color': const Color(0xFF2563EB),
        };

      case 'complaint':
        return {
          'icon': Icons.report_problem_outlined,
          'background': const Color(0xFFFFF0E6),
          'color': const Color(0xFFEA580C),
        };

      case 'payment':
        return {
          'icon': Icons.currency_rupee_rounded,
          'background': const Color(0xFFE7F8EF),
          'color': const Color(0xFF16A34A),
        };

      case 'notice':
        return {
          'icon': Icons.campaign_outlined,
          'background': const Color(0xFFF0EAFE),
          'color': const Color(0xFF7C3AED),
        };

      default:
        return {
          'icon': Icons.notifications_active_outlined,
          'background': const Color(0xFFE8F1FF),
          'color': AppColors.primaryBlue,
        };
    }
  }

  // ------------------------------------------------------------
  // FORMAT NOTIFICATION TIME
  // ------------------------------------------------------------

  String _formatNotificationTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) {
      return '';
    }

    final parsedDate = DateTime.tryParse(dateTime);

    if (parsedDate == null) {
      return dateTime;
    }

    final date = parsedDate.toLocal();

    final day = date.day.toString().padLeft(2, '0');
    final month = [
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
    ][date.month - 1];

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day $month ${date.year}, $hour:$minute $period';
  }

  // ------------------------------------------------------------
  // MARK ALL AS READ
  // ------------------------------------------------------------

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0) return;

    try {
      await ApiService.markAllNotificationsAsRead(
        pgId: widget.pgId,
      );

      if (!mounted) return;

      setState(() {
        for (final notification in _notifications) {
          notification['isRead'] = true;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ------------------------------------------------------------
  // MARK SINGLE NOTIFICATION AS READ
  // ------------------------------------------------------------

  Future<void> _markAsRead(int index) async {
    if (_notifications[index]['isRead'] == true) {
      return;
    }

    final notificationId = _notifications[index]['id'];

    try {
      await ApiService.markNotificationAsRead(
        pgId: widget.pgId,
        notificationId: notificationId,
      );

      if (!mounted) return;

      setState(() {
        _notifications[index]['isRead'] = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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

    final controller = messenger.showSnackBar(
      SnackBar(
        content: const Text('Notification deleted'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            if (!mounted) return;

            setState(() {
              final originalIndex = index.clamp(
                0,
                _notifications.length,
              );

              _notifications.insert(
                originalIndex,
                deletedNotification,
              );
            });
          },
        ),
      ),
    );

    // Delete from database only when Undo is not pressed.
    controller.closed.then((reason) async {
      if (reason == SnackBarClosedReason.action) {
        return;
      }

      try {
        await ApiService.deleteNotification(
          pgId: widget.pgId,
          notificationId: deletedNotification['id'],
        );
      } catch (e) {
        if (!mounted) return;

        setState(() {
          final alreadyExists = _notifications.any(
                (notification) =>
            notification['id'] == deletedNotification['id'],
          );

          if (!alreadyExists) {
            final originalIndex = index.clamp(
              0,
              _notifications.length,
            );

            _notifications.insert(
              originalIndex,
              deletedNotification,
            );
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unable to delete notification: '
                  '${e.toString().replaceFirst('Exception: ', '')}',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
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
      key: ValueKey(notification['id']),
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
            color: isRead
                ? AppColors.surface
                : const Color(0xFFEFF6FF),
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
                            margin: const EdgeInsets.only(
                              top: 5,
                              left: 8,
                            ),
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
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
          ),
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
          if (!_isLoading && _errorMessage == null && _unreadCount > 0)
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

      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryBlue,
        ),
      )
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 45,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchNotifications,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      )
          : _notifications.isEmpty
          ? _emptyState()
          : Column(
        children: [
          // ------------------------------------------------
          // NOTIFICATION SUMMARY
          // ------------------------------------------------

          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(
              20,
              14,
              20,
              14,
            ),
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
                      color: AppColors.primaryBlue
                          .withOpacity(0.10),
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
              padding: const EdgeInsets.fromLTRB(
                16,
                14,
                16,
                25,
              ),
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
