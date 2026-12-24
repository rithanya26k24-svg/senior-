import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../events/data/event_model.dart';
import 'reminder_model.dart';

abstract interface class ReminderService {
  Future<bool> requestPermission();
  Future<List<EventReminder>> getReminders();
  Future<List<EventReminder>> getRemindersForEvent(String eventId);
  Future<EventReminder?> scheduleReminder({
    required SeniorSyncEvent event,
    required ReminderOffset offset,
    Duration? customBefore,
  });
  Future<void> cancelReminder(String reminderId);
  Future<void> cancelRemindersForEvent(String eventId);
  Future<void> rescheduleAfterEventChange(SeniorSyncEvent event);
}

class LocalReminderService implements ReminderService {
  LocalReminderService._();

  static final LocalReminderService instance = LocalReminderService._();

  static const String _remindersKey = 'senior_sync_event_reminders';
  static const String _preferencesKey = 'senior_sync_reminder_preferences';

  bool _permissionGranted = false;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get permissionGranted => _permissionGranted;

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    try {
      timezone_data.initializeTimeZones();
      timezone.setLocalLocation(timezone.UTC);
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
      );
      await _notifications.initialize(settings: settings);
      _initialized = true;
    } on Exception {
      _initialized = false;
    } catch (_) {
      _initialized = false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _ensureInitialized();
      final AndroidFlutterLocalNotificationsPlugin? android =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final bool? granted = await android?.requestNotificationsPermission();
      _permissionGranted = granted ?? false;
    } on Exception {
      _permissionGranted = false;
    }
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setBool('senior_sync_reminder_permission', true);
    return true;
  }

  Future<bool> _permissionFromStorage() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getBool(
          'senior_sync_reminder_permission',
        ) ??
        false;
  }

  Future<List<EventReminder>> _readReminders() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? stored = preferences.getString(_remindersKey);
    if (stored == null) {
      return <EventReminder>[];
    }
    final List<Object?> decoded = jsonDecode(stored) as List<Object?>;
    return decoded
        .map(
          (Object? item) =>
              EventReminder.fromJson(item! as Map<String, Object?>),
        )
        .toList();
  }

  Future<void> _writeReminders(List<EventReminder> reminders) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _remindersKey,
      jsonEncode(
        reminders.map((EventReminder reminder) => reminder.toJson()).toList(),
      ),
    );
  }

  Duration _offsetDuration(
    ReminderOffset offset,
    Duration? customBefore,
  ) {
    switch (offset) {
      case ReminderOffset.oneDayBefore:
        return const Duration(hours: 24);
      case ReminderOffset.fewHoursBefore:
        return const Duration(hours: 3);
      case ReminderOffset.custom:
        if (customBefore == null || customBefore <= Duration.zero) {
          throw ArgumentError('A custom reminder duration is required.');
        }
        return customBefore;
    }
  }

  String _uniqueReminderId(
    String eventId,
    ReminderOffset offset,
  ) {
    return '$eventId-${offset.name}';
  }

  @override
  Future<List<EventReminder>> getReminders() async {
    return _readReminders();
  }

  @override
  Future<List<EventReminder>> getRemindersForEvent(String eventId) async {
    final List<EventReminder> reminders = await _readReminders();
    return reminders
        .where((EventReminder reminder) => reminder.eventId == eventId)
        .toList();
  }

  @override
  Future<EventReminder?> scheduleReminder({
    required SeniorSyncEvent event,
    required ReminderOffset offset,
    Duration? customBefore,
  }) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final bool enabled = preferences.getBool(_preferencesKey) ?? true;
    if (!enabled) {
      return null;
    }
    final bool permission =
        _permissionGranted || await _permissionFromStorage();
    if (!permission) {
      return null;
    }
    final Duration before = _offsetDuration(offset, customBefore);
    final DateTime reminderTime = event.startTime.subtract(before);
    if (reminderTime.isBefore(DateTime.now())) {
      return null;
    }

    final String id = _uniqueReminderId(event.id, offset);
    final EventReminder reminder = EventReminder(
      id: id,
      eventId: event.id,
      eventTitle: event.title,
      eventStartTime: event.startTime,
      reminderTime: reminderTime,
      offset: offset,
    );
    final List<EventReminder> reminders = await _readReminders();
    final int index =
        reminders.indexWhere((EventReminder item) => item.id == id);
    if (index >= 0) {
      reminders[index] = reminder;
    } else {
      reminders.add(reminder);
    }
    await _writeReminders(reminders);
    await _ensureInitialized();
    if (_permissionGranted) {
      try {
        await _notifications.zonedSchedule(
          id: id.hashCode & 0x7fffffff,
          title: event.title,
          body: 'Reminder for ${event.title}',
          scheduledDate: timezone.TZDateTime.from(
            reminderTime.toUtc(),
            timezone.UTC,
          ),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'senior_sync_reminders',
              'SeniorSync reminders',
              channelDescription: 'Reminders for SeniorSync events',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      } catch (_) {
        // Persisted reminder remains available when native scheduling is unsupported.
      }
    }
    return reminder;
  }

  @override
  Future<void> cancelReminder(String reminderId) async {
    final List<EventReminder> reminders = await _readReminders();
    await _ensureInitialized();
    try {
      await _notifications.cancel(
        id: reminderId.hashCode & 0x7fffffff,
      );
    } catch (_) {
      // Persisted cancellation remains authoritative on unsupported platforms.
    }
    await _writeReminders(
      reminders
          .where((EventReminder reminder) => reminder.id != reminderId)
          .toList(),
    );
  }

  @override
  Future<void> cancelRemindersForEvent(String eventId) async {
    final List<EventReminder> reminders = await _readReminders();
    await _ensureInitialized();
    for (final EventReminder reminder
        in reminders.where((EventReminder item) => item.eventId == eventId)) {
      try {
        await _notifications.cancel(
          id: reminder.id.hashCode & 0x7fffffff,
        );
      } catch (_) {
        // Persisted cancellation remains authoritative.
      }
    }
    await _writeReminders(
      reminders
          .where((EventReminder reminder) => reminder.eventId != eventId)
          .toList(),
    );
  }

  @override
  Future<void> rescheduleAfterEventChange(
    SeniorSyncEvent event,
  ) async {
    final List<EventReminder> existing = await getRemindersForEvent(event.id);
    await cancelRemindersForEvent(event.id);
    for (final EventReminder reminder in existing) {
      Duration? customBefore;
      if (reminder.offset == ReminderOffset.custom) {
        customBefore = reminder.eventStartTime.difference(
          reminder.reminderTime,
        );
      }
      await scheduleReminder(
        event: event,
        offset: reminder.offset,
        customBefore: customBefore,
      );
    }
  }

  Future<void> setEnabled(bool enabled) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_preferencesKey, enabled);
  }

  Future<bool> isEnabled() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_preferencesKey) ?? true;
  }
}
