import 'package:flutter/material.dart';

import '../../../core/services/role_session_service.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../data/notification_item.dart';
import '../data/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<NotificationItem>> _notificationsFuture;
  bool _showPreferences = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<String> _userId() async {
    await RoleSessionService.instance.initialize();
    return RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
  }

  void _reload() {
    setState(() {
      _notificationsFuture = _loadNotifications();
    });
  }

  Future<List<NotificationItem>> _loadNotifications() async {
    final String userId = await _userId();
    return LocalNotificationService.instance.getNotifications(userId);
  }

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.newEvent:
        return Icons.event_available;
      case NotificationType.attendanceConfirmed:
        return Icons.fact_check;
      case NotificationType.eventUpdate:
        return Icons.update;
      case NotificationType.venueChange:
        return Icons.place;
      case NotificationType.cancellation:
        return Icons.event_busy;
      case NotificationType.organizerAnnouncement:
        return Icons.campaign;
    }
  }

  String _timeLabel(DateTime createdAt) {
    final Duration difference = DateTime.now().difference(createdAt);
    if (difference.inMinutes < 1) {
      return 'Now';
    }
    if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }
    return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
  }

  Future<void> _markAllRead() async {
    await LocalNotificationService.instance.markAllAsRead();
    _reload();
  }

  Future<void> _delete(String notificationId) async {
    await LocalNotificationService.instance.deleteNotification(notificationId);
    _reload();
  }

  Future<void> _markRead(NotificationItem item) async {
    if (!item.read) {
      await LocalNotificationService.instance.markAsRead(item.id);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Notifications',
      actions: <Widget>[
        IconButton(
          tooltip: 'Notification preferences',
          onPressed: () {
            setState(() {
              _showPreferences = !_showPreferences;
            });
          },
          icon: const Icon(Icons.tune),
        ),
      ],
      body: FutureBuilder<List<NotificationItem>>(
        future: _notificationsFuture,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<NotificationItem>> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading notifications...',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return AppEmptyState(
              icon: Icons.error_outline,
              title: 'Notifications unavailable',
              message: 'We could not load your notifications.',
              action: FilledButton(
                onPressed: _reload,
                child: const Text('Try again'),
              ),
            );
          }
          final List<NotificationItem> notifications =
              snapshot.data ?? <NotificationItem>[];
          final int unread =
              notifications.where((NotificationItem item) => !item.read).length;

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        unread == 0
                            ? 'No unread notifications'
                            : '$unread unread',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: unread == 0 ? null : _markAllRead,
                      child: const Text('Mark all read'),
                    ),
                  ],
                ),
                if (_showPreferences)
                  _NotificationPreferences(
                    onChanged: _reload,
                  ),
                if (_showPreferences) const SizedBox(height: 16),
                if (notifications.isEmpty)
                  const AppEmptyState(
                    icon: Icons.notifications_none,
                    title: 'No notifications',
                    message: 'New activity updates will appear here.',
                  )
                else
                  Column(
                    children: notifications
                        .map(
                          (NotificationItem item) => Card(
                            color: item.read
                                ? null
                                : Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: Icon(
                                _iconForType(item.type),
                                size: 32,
                              ),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: item.read
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${item.message}\n${_timeLabel(item.createdAt)}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              isThreeLine: true,
                              onTap: () => _markRead(item),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'Notification actions',
                                onSelected: (String value) {
                                  if (value == 'read') {
                                    _markRead(item);
                                  } else if (value == 'delete') {
                                    _delete(item.id);
                                  }
                                },
                                itemBuilder: (_) => <PopupMenuEntry<String>>[
                                  if (!item.read)
                                    const PopupMenuItem<String>(
                                      value: 'read',
                                      child: Text('Mark as read'),
                                    ),
                                  const PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationPreferences extends StatefulWidget {
  const _NotificationPreferences({
    required this.onChanged,
  });

  final VoidCallback onChanged;

  @override
  State<_NotificationPreferences> createState() =>
      _NotificationPreferencesState();
}

class _NotificationPreferencesState extends State<_NotificationPreferences> {
  final Map<NotificationType, bool> _values = <NotificationType, bool>{};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final NotificationType type in NotificationType.values) {
      _values[type] =
          await LocalNotificationService.instance.isTypeEnabled(type);
    }
    if (mounted) {
      setState(() {
        _loaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: LinearProgressIndicator(),
        ),
      );
    }
    return Card(
      child: Column(
        children: NotificationType.values.map((
          NotificationType type,
        ) {
          final String label = switch (type) {
            NotificationType.newEvent => 'New events',
            NotificationType.attendanceConfirmed => 'Attendance confirmation',
            NotificationType.eventUpdate => 'Event updates',
            NotificationType.venueChange => 'Venue changes',
            NotificationType.cancellation => 'Cancellations',
            NotificationType.organizerAnnouncement => 'Organizer announcements',
          };
          return SwitchListTile(
            title: Text(label),
            value: _values[type] ?? true,
            onChanged: (bool value) async {
              await LocalNotificationService.instance
                  .setTypeEnabled(type, value);
              setState(() {
                _values[type] = value;
              });
              widget.onChanged();
            },
          );
        }).toList(),
      ),
    );
  }
}
