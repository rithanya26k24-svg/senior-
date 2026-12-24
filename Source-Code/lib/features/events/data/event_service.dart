import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/role_session_service.dart';
import '../../notifications/data/notification_item.dart';
import '../../notifications/data/notification_service.dart';
import '../../reminders/data/reminder_service.dart';
import 'event_model.dart';

abstract interface class EventService {
  Future<List<SeniorSyncEvent>> getEvents();
  Future<SeniorSyncEvent?> getEventById(String id);
  Future<void> joinEvent(String eventId);
  Future<void> leaveEvent(String eventId);
  Future<void> markAttended(String eventId);
  Future<SeniorSyncEvent> createEvent(SeniorSyncEvent event);
  Future<SeniorSyncEvent> updateEvent(SeniorSyncEvent event);
  Future<void> deleteEvent(String eventId);
}

class LocalEventService implements EventService {
  LocalEventService._();

  static final LocalEventService instance = LocalEventService._();

  static const String _eventsKey = 'senior_sync_event_details';

  String _canonicalEventId(String eventId) {
    switch (eventId) {
      case 'morning-walk':
      case 'wellness-session':
        return 'community-wellness';
      case 'history-club':
        return 'history-walk';
      case 'game-afternoon':
        return 'board-games';
      default:
        return eventId;
    }
  }

  Future<List<SeniorSyncEvent>> _seedEvents() async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<SeniorSyncEvent> events = <SeniorSyncEvent>[
      SeniorSyncEvent(
        id: 'community-wellness',
        title: 'Community Wellness',
        description:
            'A gentle guided session with light movement, breathing exercises and time to socialize with neighbors.',
        startTime: today.add(const Duration(days: 1, hours: 9)),
        endTime: today.add(const Duration(days: 1, hours: 11)),
        venue: 'Community Wellness Hall',
        address: '24 Garden Road, Central District',
        landmark: 'Opposite Central Library',
        organizerName: 'Community Health Team',
        organizerContact: '+91 98765 43210',
        capacity: 40,
        registeredCount: 28,
        registrationDeadline: today.add(const Duration(days: 1, hours: 7)),
        status: EventAvailabilityStatus.available,
        attendanceStatus: EventAttendanceStatus.confirmed,
      ),
      SeniorSyncEvent(
        id: 'history-walk',
        title: 'Local History Walk',
        description:
            'Explore nearby landmarks with a friendly local guide. Seating breaks and a slower walking pace are included.',
        startTime: today.add(const Duration(days: 3, hours: 10)),
        endTime: today.add(const Duration(days: 3, hours: 12)),
        venue: 'Heritage Museum Entrance',
        address: '8 Museum Avenue, Old Town',
        landmark: 'At the museum clock tower',
        organizerName: 'Old Town Heritage Society',
        organizerContact: '+91 91234 56780',
        capacity: 25,
        registeredCount: 25,
        registrationDeadline: today.add(const Duration(days: 2, hours: 18)),
        status: EventAvailabilityStatus.unavailable,
        attendanceStatus: EventAttendanceStatus.pending,
      ),
      SeniorSyncEvent(
        id: 'board-games',
        title: 'Board Games Afternoon',
        description:
            'Meet other community members for relaxed board games, tea and conversation.',
        startTime: today.add(const Duration(days: 5, hours: 15)),
        endTime: today.add(const Duration(days: 5, hours: 17)),
        venue: 'Community Hall',
        address: '12 Peace Street, Green Park',
        landmark: 'Next to the senior citizens center',
        organizerName: 'Green Park Activities Group',
        organizerContact: '+91 90000 12345',
        capacity: 30,
        registeredCount: 12,
        registrationDeadline: today.add(const Duration(days: 4, hours: 18)),
        status: EventAvailabilityStatus.available,
        attendanceStatus: EventAttendanceStatus.notRegistered,
      ),
      SeniorSyncEvent(
        id: 'cancelled-art-class',
        title: 'Watercolour Art Class',
        description:
            'A beginner-friendly art class that has been cancelled by the organizer.',
        startTime: today.add(const Duration(days: 7, hours: 11)),
        endTime: today.add(const Duration(days: 7, hours: 13)),
        venue: 'Art Activity Room',
        address: '5 Arts Lane',
        landmark: 'Behind the city market',
        organizerName: 'Creative Seniors',
        organizerContact: '+91 90000 67890',
        capacity: 20,
        registeredCount: 8,
        registrationDeadline: today.add(const Duration(days: 6, hours: 18)),
        status: EventAvailabilityStatus.cancelled,
        attendanceStatus: EventAttendanceStatus.cancelled,
      ),
      SeniorSyncEvent(
        id: 'completed-music-hour',
        title: 'Community Music Hour',
        description:
            'A completed community music session. Attendance details remain available for reference.',
        startTime: today.subtract(const Duration(days: 2, hours: 2)),
        endTime: today.subtract(const Duration(days: 2)),
        venue: 'Main Community Hall',
        address: '12 Peace Street, Green Park',
        landmark: 'Beside the senior citizens center',
        organizerName: 'Green Park Activities Group',
        organizerContact: '+91 90000 12345',
        capacity: 50,
        registeredCount: 42,
        registrationDeadline: today.subtract(const Duration(days: 3)),
        status: EventAvailabilityStatus.completed,
        attendanceStatus: EventAttendanceStatus.attended,
      ),
    ];

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _eventsKey,
      jsonEncode(
        events.map((SeniorSyncEvent event) => event.toJson()).toList(),
      ),
    );
    return events;
  }

  Future<List<SeniorSyncEvent>> _readEvents() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? stored = preferences.getString(_eventsKey);
    if (stored == null) {
      return _seedEvents();
    }
    final List<Object?> decoded = jsonDecode(stored) as List<Object?>;
    return decoded
        .map(
          (Object? item) =>
              SeniorSyncEvent.fromJson(item! as Map<String, Object?>),
        )
        .toList();
  }

  Future<void> _writeEvents(List<SeniorSyncEvent> events) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _eventsKey,
      jsonEncode(
        events.map((SeniorSyncEvent event) => event.toJson()).toList(),
      ),
    );
  }

  @override
  Future<List<SeniorSyncEvent>> getEvents() async {
    return _readEvents();
  }

  @override
  Future<SeniorSyncEvent?> getEventById(String id) async {
    final List<SeniorSyncEvent> events = await _readEvents();
    final String canonicalId = _canonicalEventId(id);
    for (final SeniorSyncEvent event in events) {
      if (event.id == canonicalId) {
        return event;
      }
    }
    return null;
  }

  @override
  Future<void> joinEvent(String eventId) async {
    final List<SeniorSyncEvent> events = await _readEvents();
    final String canonicalId = _canonicalEventId(eventId);
    await _writeEvents(
      events.map((SeniorSyncEvent event) {
        if (event.id != canonicalId) {
          return event;
        }
        if (event.status != EventAvailabilityStatus.available ||
            event.registeredCount >= event.capacity ||
            event.registrationDeadline.isBefore(DateTime.now())) {
          return event;
        }
        return event.copyWith(
          attendanceStatus: EventAttendanceStatus.confirmed,
        );
      }).toList(),
    );
  }

  @override
  Future<void> leaveEvent(String eventId) async {
    final List<SeniorSyncEvent> events = await _readEvents();
    final String canonicalId = _canonicalEventId(eventId);
    await _writeEvents(
      events.map((SeniorSyncEvent event) {
        return event.id == canonicalId
            ? event.copyWith(
                attendanceStatus: EventAttendanceStatus.notRegistered,
              )
            : event;
      }).toList(),
    );
  }

  @override
  Future<void> markAttended(String eventId) async {
    final List<SeniorSyncEvent> events = await _readEvents();
    await _writeEvents(
      events.map((SeniorSyncEvent event) {
        return event.id == eventId
            ? event.copyWith(
                attendanceStatus: EventAttendanceStatus.attended,
              )
            : event;
      }).toList(),
    );
  }

  @override
  Future<SeniorSyncEvent> createEvent(SeniorSyncEvent event) async {
    final List<SeniorSyncEvent> events = await _readEvents();
    await _writeEvents(<SeniorSyncEvent>[event, ...events]);
    await RoleSessionService.instance.initialize();
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    await LocalNotificationService.instance.addNotification(
      userId: userId,
      title: 'New event: ${event.title}',
      message: 'A new event has been added to the calendar.',
      type: NotificationType.newEvent,
      eventId: event.id,
    );
    return event;
  }

  @override
  Future<SeniorSyncEvent> updateEvent(SeniorSyncEvent event) async {
    final List<SeniorSyncEvent> events = await _readEvents();
    bool found = false;
    final List<SeniorSyncEvent> updated =
        events.map((SeniorSyncEvent existing) {
      if (existing.id == event.id) {
        found = true;
        return event;
      }
      return existing;
    }).toList();
    if (!found) {
      throw StateError('Event not found.');
    }
    await _writeEvents(updated);
    await LocalReminderService.instance.rescheduleAfterEventChange(event);
    await RoleSessionService.instance.initialize();
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    SeniorSyncEvent? previous;
    for (final SeniorSyncEvent item in events) {
      if (item.id == event.id) {
        previous = item;
        break;
      }
    }
    NotificationType notificationType = NotificationType.eventUpdate;
    String notificationMessage = '${event.title} has been updated.';
    if (previous != null &&
        previous.status != EventAvailabilityStatus.cancelled &&
        event.status == EventAvailabilityStatus.cancelled) {
      notificationType = NotificationType.cancellation;
      notificationMessage = '${event.title} has been cancelled.';
    } else if (previous != null &&
        (previous.address != event.address ||
            previous.venue != event.venue ||
            previous.landmark != event.landmark)) {
      notificationType = NotificationType.venueChange;
      notificationMessage =
          'The venue information for ${event.title} has changed.';
    }
    await LocalNotificationService.instance.addNotification(
      userId: userId,
      title: event.title,
      message: notificationMessage,
      type: notificationType,
      eventId: event.id,
    );
    return event;
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    final List<SeniorSyncEvent> events = await _readEvents();
    await LocalReminderService.instance.cancelRemindersForEvent(eventId);
    final List<SeniorSyncEvent> remaining =
        events.where((SeniorSyncEvent event) => event.id != eventId).toList();
    await _writeEvents(remaining);
    await RoleSessionService.instance.initialize();
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    await LocalNotificationService.instance.addNotification(
      userId: userId,
      title: 'Event removed',
      message: 'An event was removed from the calendar.',
      type: NotificationType.cancellation,
      eventId: eventId,
    );
  }
}
