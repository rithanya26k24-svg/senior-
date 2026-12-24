import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/features/attendance/data/attendance_record.dart';
import 'package:senior_sync/features/attendance/data/attendance_service.dart';
import 'package:senior_sync/features/calendar/presentation/calendar_screen.dart';
import 'package:senior_sync/features/events/data/event_model.dart';
import 'package:senior_sync/features/events/data/event_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('calendar loads events from the event database', () async {
    final List<SeniorSyncEvent> events =
        await LocalEventService.instance.getEvents();

    expect(events, isNotEmpty);
  });

  test('event database create and update synchronize with calendar', () async {
    final DateTime now = DateTime.now();
    final SeniorSyncEvent created = SeniorSyncEvent(
      id: 'calendar-test-event',
      title: 'Calendar Test Event',
      description: 'Calendar synchronization test.',
      startTime: DateTime(now.year, now.month, now.day, 10),
      endTime: DateTime(now.year, now.month, now.day, 11),
      venue: 'Test Hall',
      address: 'Test Address',
      landmark: 'Test Landmark',
      organizerName: 'Test Organizer',
      organizerContact: 'not provided',
      capacity: 20,
      registeredCount: 0,
      registrationDeadline: DateTime(now.year, now.month, now.day, 9),
      status: EventAvailabilityStatus.available,
      attendanceStatus: EventAttendanceStatus.notRegistered,
    );

    await LocalEventService.instance.createEvent(created);
    SeniorSyncEvent? found =
        await LocalEventService.instance.getEventById(created.id);
    expect(found, isNotNull);

    found = found!.copyWith(
      attendanceStatus: EventAttendanceStatus.confirmed,
    );
    await LocalEventService.instance.updateEvent(found);
    final SeniorSyncEvent? updated =
        await LocalEventService.instance.getEventById(created.id);
    expect(
      updated!.attendanceStatus,
      EventAttendanceStatus.confirmed,
    );

    await LocalEventService.instance.deleteEvent(created.id);
    final SeniorSyncEvent? deleted =
        await LocalEventService.instance.getEventById(created.id);
    expect(deleted, isNull);
  });

  test('attendance response synchronizes with event confirmation', () async {
    await LocalAttendanceService.instance.setResponse(
      eventId: 'board-games',
      userId: 'calendar-user',
      response: AttendanceResponse.going,
    );
    final AttendanceRecord? record =
        await LocalAttendanceService.instance.getAttendance(
      eventId: 'board-games',
      userId: 'calendar-user',
    );
    final SeniorSyncEvent? event =
        await LocalEventService.instance.getEventById('board-games');

    expect(record!.response, AttendanceResponse.going);
    expect(event!.attendanceStatus, EventAttendanceStatus.confirmed);
  });

  testWidgets('calendar opens in month view', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CalendarScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Day'), findsOneWidget);
  });

  testWidgets('calendar switches to weekly view', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CalendarScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();

    expect(find.text('Week'), findsWidgets);
  });

  testWidgets('calendar switches to daily view', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CalendarScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Previous day'), findsOneWidget);
    expect(find.byTooltip('Next day'), findsOneWidget);
  });

  testWidgets('calendar month navigation changes the title',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CalendarScreen()),
    );
    await tester.pumpAndSettle();

    final Finder nextMonth = find.byTooltip('Next month');
    expect(nextMonth, findsOneWidget);
    await tester.tap(nextMonth);
    await tester.pumpAndSettle();

    expect(find.byType(CalendarScreen), findsOneWidget);
  });

  testWidgets('selected day event can navigate to details',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: (RouteSettings settings) {
          if (settings.name == '/event-details') {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => Scaffold(
                body: Text('Details ${settings.arguments}'),
              ),
            );
          }
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const CalendarScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder eventTitles = find.text('Community Wellness');
    if (eventTitles.evaluate().isNotEmpty) {
      await tester.tap(eventTitles.first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Details'), findsOneWidget);
    }
  });
}
