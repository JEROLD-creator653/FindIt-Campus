import 'package:flutter/material.dart';

class NotificationBadge extends StatelessWidget {
  final int count;

  const NotificationBadge({Key? key, required this.count}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class NotificationCenter extends StatelessWidget {
  final List<Map<String, dynamic>> notifications;
  final VoidCallback? onMarkAllAsRead;
  final Function(String)? onDeleteNotification;

  const NotificationCenter({
    Key? key,
    required this.notifications,
    this.onMarkAllAsRead,
    this.onDeleteNotification,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: onMarkAllAsRead,
              child: const Text('Mark all as read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationCard(
                  notification: notification,
                  onDelete: () {
                    if (onDeleteNotification != null) {
                      onDeleteNotification!(notification['id']);
                    }
                  },
                );
              },
            ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final Map<String, dynamic> notification;
  final VoidCallback? onDelete;

  const _NotificationCard({
    required this.notification,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = notification['read'] == true;
    final type = notification['type'] ?? 'info';

    IconData getIcon() {
      switch (type) {
        case 'message':
          return Icons.message_outlined;
        case 'match':
          return Icons.favorite_outline;
        case 'update':
          return Icons.info_outline;
        default:
          return Icons.notifications_outlined;
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: isRead ? Colors.transparent : Theme.of(context).colorScheme.primaryContainer,
      child: ListTile(
        leading: Icon(getIcon()),
        title: Text(notification['title'] ?? 'Notification'),
        subtitle: Text(
          notification['message'] ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close, size: 20),
          onPressed: onDelete,
        ),
        onTap: () {},
      ),
    );
  }
}
