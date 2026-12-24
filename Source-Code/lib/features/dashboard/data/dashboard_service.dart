import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/role_session_service.dart';
import '../../attendance/data/attendance_record.dart';
import '../../attendance/data/attendance_service.dart';
import 'dashboard_models.dart';

abstract interface class DashboardService {
  Future<SeniorDashboardData> getDashboardData();
  Future<void> confirmEvent(String eventId);
  Future<void> declineEvent(String eventId);
  Future<void> dismissReminder(String reminderId);
  Future<void> markAnnouncementRead(String announcementId);
}

class LocalDashboardService implements DashboardService {
  LocalDashboardService._();

  static final LocalDashboardService instance = LocalDashboardService._();

  static const String _eventsKey = 'senior_sync_dashboard_events';
  static const String _dismissedRemindersKey =
      'senior_sync_dismissed_reminders';
  static const String _readAnnouncementsKey = 'senior_sync_read_announcements';

  final List<DashboardAnnouncement> _announcements =
      const <DashboardAnnouncement>[
    DashboardAnnouncement(
      id: 'welcome',
      title: 'Community notice',
      message: 'The community center is open for in-person activities.',
    ),
  ];

  final List<DashboardReminder> _reminders = <DashboardReminder>[
    DashboardReminder(
      id: 'check-attendance',
      title: 'Check in for your activity',
      time: DateTime.now().add(const Duration(hours: 2)),
    ),
  ];

  Future<List<DashboardEvent>> _readEvents() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? stored = preferences.getString(_eventsKey);
    if (stored != null) {
      final List<Object?> decoded = jsonDecode(stored) as List<Object?>;
      return decoded
          .map(
            (Object? item) =>
                DashboardEvent.fromJson(item! as Map<String, Object?>),
          )
          .toList();
    }

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<DashboardEvent> demoEvents = <DashboardEvent>[
      DashboardEvent(
        id: 'morning-walk',
        title: 'Morning community walk',
        location: 'Community garden',
        startTime: today.add(const Duration(hours: 9)),
        status: DashboardEventStatus.confirmed,
      ),
      DashboardEvent(
        id: 'wellness-session',
        title: 'Wellness check-in',
        location: 'Health room',
        startTime: today.add(const Duration(hours: 14)),
        status: DashboardEventStatus.pending,
      ),
      DashboardEvent(
        id: 'history-club',
        title: 'Local history club',
        location: 'Library room 2',
        startTime: today.add(const Duration(days: 2, hours: 11)),
        status: DashboardEventStatus.confirmed,
      ),
      DashboardEvent(
        id: 'game-afternoon',
        title: 'Board games afternoon',
        location: 'Community hall',
        startTime: today.add(const Duration(days: 5, hours: 15)),
        status: DashboardEventStatus.pending,
      ),
    ];
    await _writeEvents(demoEvents);
    return demoEvents;
  }

  Future<void> _writeEvents(List<DashboardEvent> events) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _eventsKey,
      jsonEncode(
        events.map((DashboardEvent event) => event.toJson()).toList(),
      ),
    );
  }

  @override
  Future<SeniorDashboardData> getDashboardData() async {
    final List<DashboardEvent> events = await _readEvents();
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime endOfToday = today.add(const Duration(days: 1));
    final DateTime endOfWeek = today.add(const Duration(days: 7));
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final Set<String> dismissedReminders =
        preferences.getStringList(_dismissedRemindersKey)?.toSet() ??
            <String>{};
    final Set<String> readAnnouncements =
        preferences.getStringList(_readAnnouncementsKey)?.toSet() ?? <String>{};

    final List<DashboardEvent> todayEvents = events
        .where(
          (DashboardEvent event) =>
              !event.startTime.isBefore(today) &&
              event.startTime.isBefore(endOfToday),
        )
        .toList();
    final List<DashboardEvent> upcomingEvents = events
        .where(
          (DashboardEvent event) =>
              event.startTime.isAfter(today) &&
              event.startTime.isBefore(endOfWeek),
        )
        .toList();
    final List<DashboardEvent> weeklyEvents =
        upcomingEvents.where((DashboardEvent event) {
      return event.startTime.isBefore(endOfWeek);
    }).toList();

    return SeniorDashboardData(
      todayEvents: todayEvents,
      upcomingEvents: upcomingEvents,
      weeklyEvents: weeklyEvents,
      pendingEvents: events
          .where((DashboardEvent event) =>
              event.status == DashboardEventStatus.pending)
          .toList(),
      confirmedEvents: events
          .where((DashboardEvent event) =>
              event.status == DashboardEventStatus.confirmed)
          .toList(),
      announcements: _announcements
          .where(
            (DashboardAnnouncement announcement) =>
                !readAnnouncements.contains(announcement.id),
          )
          .toList(),
      reminders: _reminders
          .where(
            (DashboardReminder reminder) =>
                !dismissedReminders.contains(reminder.id),
          )
          .toList(),
    );
  }

  @override
  Future<void> confirmEvent(String eventId) async {
    final List<DashboardEvent> events = await _readEvents();
    await _writeEvents(
      events.map((DashboardEvent event) {
        return event.id == eventId
            ? event.copyWith(status: DashboardEventStatus.confirmed)
            : event;
      }).toList(),
    );
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    await LocalAttendanceService.instance.setResponse(
      eventId: eventId,
      userId: userId,
      response: AttendanceResponse.going,
    );
  }

  @override
  Future<void> declineEvent(String eventId) async {
    final List<DashboardEvent> events = await _readEvents();
    await _writeEvents(
      events.where((DashboardEvent event) => event.id != eventId).toList(),
    );
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    await LocalAttendanceService.instance.setResponse(
      eventId: eventId,
      userId: userId,
      response: AttendanceResponse.notGoing,
    );
  }

  @override
  Future<void> dismissReminder(String reminderId) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final List<String> dismissed =
        preferences.getStringList(_dismissedRemindersKey) ?? <String>[];
    if (!dismissed.contains(reminderId)) {
      await preferences.setStringList(
        _dismissedRemindersKey,
        <String>[...dismissed, reminderId],
      );
    }
  }

  @override
  Future<void> markAnnouncementRead(String announcementId) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final List<String> read =
        preferences.getStringList(_readAnnouncementsKey) ?? <String>[];
    if (!read.contains(announcementId)) {
      await preferences.setStringList(
        _readAnnouncementsKey,
        <String>[...read, announcementId],
      );
    }
  }
}
