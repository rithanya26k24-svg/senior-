import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/role_session_service.dart';
import 'notification_item.dart';

abstract interface class NotificationService {
  Future<List<NotificationItem>> getNotifications(String userId);
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String notificationId);
  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? eventId,
  });
  Future<int> getUnreadCount(String userId);
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  static const String _notificationsKey = 'senior_sync_notifications';
  static const String _preferencesKey = 'senior_sync_notification_preferences';

  Future<String> _currentUserId() async {
    await RoleSessionService.instance.initialize();
    return RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
  }

  Future<List<NotificationItem>> _readNotifications() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? stored = preferences.getString(_notificationsKey);
    if (stored == null) {
      final String userId = await _currentUserId();
      final List<NotificationItem> seeded = <NotificationItem>[
        NotificationItem(
          id: 'welcome-notification',
          userId: userId,
          title: 'Welcome to SeniorSync',
          message: 'New events and announcements will appear here.',
          createdAt: DateTime.now(),
          type: NotificationType.organizerAnnouncement,
          read: false,
        ),
        NotificationItem(
          id: 'community-wellness-notification',
          userId: userId,
          title: 'New event: Community Wellness',
          message: 'A new wellness activity has been announced.',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          type: NotificationType.newEvent,
          eventId: 'community-wellness',
          read: false,
        ),
      ];
      await preferences.setString(
        _notificationsKey,
        jsonEncode(
          seeded.map((NotificationItem item) => item.toJson()).toList(),
        ),
      );
      return seeded;
    }
    final List<Object?> decoded = jsonDecode(stored) as List<Object?>;
    return decoded
        .map(
          (Object? item) =>
              NotificationItem.fromJson(item! as Map<String, Object?>),
        )
        .toList();
  }

  Future<void> _writeNotifications(
    List<NotificationItem> notifications,
  ) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _notificationsKey,
      jsonEncode(
        notifications.map((NotificationItem item) => item.toJson()).toList(),
      ),
    );
  }

  @override
  Future<List<NotificationItem>> getNotifications(String userId) async {
    final List<NotificationItem> notifications = await _readNotifications();
    final List<NotificationItem> result = notifications
        .where((NotificationItem item) => item.userId == userId)
        .toList();
    result.sort(
      (NotificationItem first, NotificationItem second) =>
          second.createdAt.compareTo(first.createdAt),
    );
    return result;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final List<NotificationItem> notifications = await _readNotifications();
    await _writeNotifications(
      notifications.map((NotificationItem item) {
        return item.id == notificationId ? item.copyWith(read: true) : item;
      }).toList(),
    );
  }

  @override
  Future<void> markAllAsRead() async {
    final String userId = await _currentUserId();
    final List<NotificationItem> notifications = await _readNotifications();
    await _writeNotifications(
      notifications.map((NotificationItem item) {
        return item.userId == userId ? item.copyWith(read: true) : item;
      }).toList(),
    );
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    final List<NotificationItem> notifications = await _readNotifications();
    await _writeNotifications(
      notifications
          .where(
            (NotificationItem item) => item.id != notificationId,
          )
          .toList(),
    );
  }

  @override
  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? eventId,
  }) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final Set<String>? disabledTypes =
        preferences.getStringList(_preferencesKey)?.toSet();
    if (disabledTypes?.contains(type.name) ?? false) {
      return;
    }
    final List<NotificationItem> notifications = await _readNotifications();
    notifications.add(
      NotificationItem(
        id: '${type.name}-${DateTime.now().microsecondsSinceEpoch}',
        userId: userId,
        title: title,
        message: message,
        createdAt: DateTime.now(),
        type: type,
        read: false,
        eventId: eventId,
      ),
    );
    await _writeNotifications(notifications);
  }

  @override
  Future<int> getUnreadCount(String userId) async {
    final List<NotificationItem> notifications = await getNotifications(userId);
    return notifications.where((NotificationItem item) => !item.read).length;
  }

  Future<bool> isTypeEnabled(NotificationType type) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final Set<String> disabled =
        preferences.getStringList(_preferencesKey)?.toSet() ?? <String>{};
    return !disabled.contains(type.name);
  }

  Future<void> setTypeEnabled(
    NotificationType type,
    bool enabled,
  ) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final Set<String> disabled =
        preferences.getStringList(_preferencesKey)?.toSet() ?? <String>{};
    if (enabled) {
      disabled.remove(type.name);
    } else {
      disabled.add(type.name);
    }
    await preferences.setStringList(_preferencesKey, disabled.toList());
  }
}
