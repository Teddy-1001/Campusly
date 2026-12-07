import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedFilter = 0;

  final List<String> _filters = ['All', 'Unread', 'Events'];

  final List<_CampusNotification> _notifications = [
    _CampusNotification(
      title: 'New comment on your discussion',
      message: 'Brian commented on your post about programming languages.',
      time: '5 minutes ago',
      icon: Icons.chat_bubble_outline_rounded,
      color: const Color(0xFF8B7CFF),
      category: 'Discussion',
    ),
    _CampusNotification(
      title: 'Upcoming campus event',
      message:
          'Tech Innovation Summit is happening soon. Check out the details.',
      time: '30 minutes ago',
      icon: Icons.event_rounded,
      color: AppColors.primary,
      category: 'Events',
    ),
    _CampusNotification(
      title: 'New study notes available',
      message: 'A student shared new Computer Science notes.',
      time: '2 hours ago',
      icon: Icons.menu_book_rounded,
      color: const Color(0xFF38BDF8),
      category: 'Notes',
      isRead: true,
    ),
    _CampusNotification(
      title: 'Welcome to Campusly!',
      message:
          'Your campus community is ready. Start connecting with students.',
      time: 'Yesterday',
      icon: Icons.waving_hand_rounded,
      color: const Color(0xFFF59E0B),
      category: 'Announcement',
      isRead: true,
    ),
    _CampusNotification(
      title: 'New club activity',
      message: 'The Computer Science Club has posted an update.',
      time: 'Yesterday',
      icon: Icons.groups_rounded,
      color: const Color(0xFF34D399),
      category: 'Clubs',
    ),
    _CampusNotification(
      title: 'Someone liked your post',
      message: 'Your campus discussion received a new like.',
      time: '2 days ago',
      icon: Icons.favorite_rounded,
      color: const Color(0xFFFB7185),
      category: 'Discussion',
      isRead: true,
    ),
  ];

  List<_CampusNotification> get _filteredNotifications {
    switch (_selectedFilter) {
      case 1:
        return _notifications.where((item) => !item.isRead).toList();
      case 2:
        return _notifications
            .where((item) => item.category == 'Events')
            .toList();
      default:
        return _notifications;
    }
  }

  int get _unreadCount => _notifications.where((item) => !item.isRead).length;

  void _markAsRead(_CampusNotification notification) {
    setState(() {
      notification.isRead = true;
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _deleteNotification(_CampusNotification notification) {
    setState(() {
      _notifications.remove(notification);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification deleted'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _clearAllNotifications() {
    if (_notifications.isEmpty) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Clear notifications?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            'This will remove all your notifications.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _notifications.clear();
                });
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Clear all',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _filteredNotifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            _buildSummary(),

            _buildFilters(),

            Expanded(
              child: notifications.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
                      physics: const BouncingScrollPhysics(),
                      itemCount: notifications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final notification = notifications[index];

                        return _buildNotificationCard(notification);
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
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 21,
              ),
            ),
          ),

          const SizedBox(width: 15),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifications',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Stay updated with campus activity.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            color: AppColors.surface,
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.textPrimary,
              size: 25,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (value) {
              if (value == 'read') {
                _markAllAsRead();
              } else if (value == 'clear') {
                _clearAllNotifications();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'read',
                child: Row(
                  children: [
                    Icon(
                      Icons.done_all_rounded,
                      color: AppColors.textSecondary,
                      size: 19,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Mark all as read',
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Clear all',
                      style: TextStyle(color: AppColors.textPrimary),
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

  Widget _buildSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFDD2D4A), Color(0xFF9F1833)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              height: 47,
              width: 47,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.notifications_active_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_unreadCount unread notifications',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'You are all caught up with your campus.',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 23, 20, 0),
      child: Row(
        children: List.generate(_filters.length, (index) {
          final selected = _selectedFilter == index;

          String label = _filters[index];

          if (index == 1) {
            label = 'Unread ($_unreadCount)';
          }

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilter = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(
                  right: index == _filters.length - 1 ? 0 : 8,
                ),
                height: 39,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: selected
                          ? AppColors.secondary
                          : AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNotificationCard(_CampusNotification notification) {
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(17),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 23,
        ),
      ),
      onDismissed: (_) => _deleteNotification(notification),
      child: GestureDetector(
        onTap: () => _markAsRead(notification),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: notification.isRead ? AppColors.card : AppColors.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: notification.isRead
                  ? AppColors.border
                  : AppColors.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: notification.color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  notification.icon,
                  color: notification.color,
                  size: 21,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            height: 8,
                            width: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Text(
                      notification.message,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Text(
                          notification.time,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(width: 9),

                        Container(
                          height: 4,
                          width: 4,
                          decoration: const BoxDecoration(
                            color: AppColors.textSecondary,
                            shape: BoxShape.circle,
                          ),
                        ),

                        const SizedBox(width: 9),

                        Text(
                          notification.category,
                          style: TextStyle(
                            color: notification.color,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                  size: 19,
                ),
                color: AppColors.surface,
                onSelected: (value) {
                  if (value == 'read') {
                    _markAsRead(notification);
                  } else if (value == 'delete') {
                    _deleteNotification(notification);
                  }
                },
                itemBuilder: (context) => [
                  if (!notification.isRead)
                    const PopupMenuItem(
                      value: 'read',
                      child: Text(
                        'Mark as read',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isUnread = _selectedFilter == 1;
    final isEvents = _selectedFilter == 2;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 85,
              width: 85,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                isUnread
                    ? Icons.done_all_rounded
                    : isEvents
                    ? Icons.event_busy_rounded
                    : Icons.notifications_off_outlined,
                color: AppColors.primary,
                size: 37,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              isUnread
                  ? 'You are all caught up!'
                  : isEvents
                  ? 'No event notifications'
                  : 'No notifications yet',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              isUnread
                  ? 'You have no unread notifications.'
                  : isEvents
                  ? 'Event updates will appear here.'
                  : 'When something happens, you will see it here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// NOTIFICATION MODEL
// ==========================================

class _CampusNotification {
  static int _nextId = 0;

  final int id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color color;
  final String category;
  bool isRead;

  _CampusNotification({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.color,
    required this.category,
    this.isRead = false,
  }) : id = _nextId++;
}
