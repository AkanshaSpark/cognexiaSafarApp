
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.notifications = _mockNotifications});

  static const List<_NotificationItem> _mockNotifications = [
    _NotificationItem(
      icon: Icons.local_offer_outlined,
      title: 'New flight deal',
      message: 'Save up to 25% on selected domestic routes this week.',
      time: '5m ago',
      iconBackground: Color(0xFFE3F2FD),
      iconColor: Color(0xFF1E88E5),
    ),
    _NotificationItem(
      icon: Icons.hotel_outlined,
      title: 'Hotel price dropped',
      message: 'A hotel in Goa is now available at a lower nightly rate.',
      time: '30m ago',
      iconBackground: Color(0xFFF3E5F5),
      iconColor: Color(0xFF8E24AA),
    ),
    _NotificationItem(
      icon: Icons.directions_bus_outlined,
      title: 'Bus booking reminder',
      message: 'Complete your pending bus booking before seats sell out.',
      time: '2h ago',
      iconBackground: Color(0xFFE8F5E9),
      iconColor: Color(0xFF43A047),
    ),
    _NotificationItem(
      icon: Icons.confirmation_num_outlined,
      title: 'Booking confirmed',
      message: 'Your recent booking has been confirmed. View details anytime.',
      time: 'Yesterday',
      iconBackground: Color(0xFFFFF3E0),
      iconColor: Color(0xFFFB8C00),
    ),
  ];

  final List<_NotificationItem> notifications;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: notifications.isEmpty
          ? const _EmptyNotificationsState()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return Card(
                  elevation: 1,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: item.iconBackground,
                      child: Icon(item.icon, color: item.iconColor),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2933),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        item.message,
                        style: const TextStyle(
                          color: Color(0xFF7B8794),
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ),
                    trailing: Text(
                      item.time,
                      style: const TextStyle(
                        color: Color(0xFF9AA5B1),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyNotificationsState extends StatelessWidget {
  const _EmptyNotificationsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.notifications_off_outlined,
              size: 58,
              color: Color(0xFF9AA5B1),
            ),
            SizedBox(height: 12),
            Text(
              'No notifications yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2933),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We will notify you about deals, booking updates, and important reminders.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF7B8794),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem {
  const _NotificationItem({
    required this.icon,
    required this.title,
    required this.message,
    required this.time,
    required this.iconBackground,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String message;
  final String time;
  final Color iconBackground;
  final Color iconColor;
}
