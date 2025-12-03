import 'package:flutter/material.dart';

// A simple data model for a notification
class NotificationItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String time;

  NotificationItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.time,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Dummy list of notifications for demonstration
  final List<NotificationItem> _notifications = [
    NotificationItem(
      icon: Icons.article,
      iconColor: Colors.blue,
      title: 'New Article Published',
      message: 'A new article in the Politics category is available.',
      time: '15 min ago',
    ),
    NotificationItem(
      icon: Icons.person,
      iconColor: Colors.green,
      title: 'Profile Update',
      message: 'Your profile information was successfully updated.',
      time: '1h ago',
    ),
    NotificationItem(
      icon: Icons.comment,
      iconColor: Colors.orange,
      title: 'New Comment',
      message: 'Someone commented on your post about technology.',
      time: '3h ago',
    ),
    NotificationItem(
      icon: Icons.security,
      iconColor: Colors.red,
      title: 'Security Alert',
      message: 'A new device has logged into your account.',
      time: '1d ago',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications vicky'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: _notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'You have no new notifications.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: notification.iconColor.withOpacity(0.1),
                      child: Icon(
                        notification.icon,
                        color: notification.iconColor,
                      ),
                    ),
                    title: Text(
                      notification.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(notification.message),
                    trailing: Text(
                      notification.time,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    onTap: () {
                      // Handle notification tap
                    },
                  ),
                );
              },
            ),
    );
  }
}
