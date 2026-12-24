import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/core/routes/app_routes.dart';
import 'package:senior_sync/core/routes/app_router.dart';
import 'package:senior_sync/features/events/data/event_model.dart';
import 'package:senior_sync/features/events/data/event_service.dart';
import 'package:senior_sync/features/events/presentation/event_details_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('event service loads event details by selected id', () async {
    final SeniorSyncEvent? event =
        await LocalEventService.instance.getEventById(
      'community-wellness',
    );

    expect(event, isNotNull);
    expect(event!.title, 'Community Wellness');
    expect(event.venue, 'Community Wellness Hall');
    expect(event.organizerContact, isNotEmpty);
    expect(event.capacity, greaterThan(0));
  });

  test('event service resolves dashboard event ids', () async {
    final SeniorSyncEvent? event =
        await LocalEventService.instance.getEventById(
      'history-club',
    );

    expect(event, isNotNull);
    expect(event!.id, 'history-walk');
  });

  test('event service registers and cancels attendance', () async {
    await LocalEventService.instance.joinEvent('board-games');
    SeniorSyncEvent? event =
        await LocalEventService.instance.getEventById('board-games');
    expect(
      event!.attendanceStatus,
      EventAttendanceStatus.confirmed,
    );

    await LocalEventService.instance.leaveEvent('board-games');
    event = await LocalEventService.instance.getEventById('board-games');
    expect(
      event!.attendanceStatus,
      EventAttendanceStatus.notRegistered,
    );
  });

  test('event service identifies unavailable, cancelled, and completed events',
      () async {
    final SeniorSyncEvent? unavailable =
        await LocalEventService.instance.getEventById('history-walk');
    final SeniorSyncEvent? cancelled =
        await LocalEventService.instance.getEventById('cancelled-art-class');
    final SeniorSyncEvent? completed =
        await LocalEventService.instance.getEventById(
      'completed-music-hour',
    );

    expect(unavailable!.status, EventAvailabilityStatus.unavailable);
    expect(cancelled!.status, EventAvailabilityStatus.cancelled);
    expect(completed!.status, EventAvailabilityStatus.completed);
  });

  testWidgets('event details screen loads selected event',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EventDetailsScreen(eventId: 'community-wellness'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Community Wellness'), findsOneWidget);
    expect(find.text('Community Wellness Hall'), findsOneWidget);
    expect(find.text('Attendance'), findsWidgets);
  });

  testWidgets('event details route receives selected event id',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRouter.generateRoute,
        initialRoute: AppRoutes.eventDetails,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This event is unavailable.'), findsOneWidget);
  });

  testWidgets('event listing opens event details', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRouter.generateRoute,
        home: const SizedBox(),
      ),
    );

    await tester.pump();
    final BuildContext context = tester.element(find.byType(SizedBox));
    Navigator.pushNamed(
      context,
      AppRoutes.eventDetails,
      arguments: 'community-wellness',
    );
    await tester.pumpAndSettle();

    expect(find.text('Community Wellness'), findsOneWidget);
  });

  testWidgets('cancelled event is handled without registration action',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EventDetailsScreen(eventId: 'cancelled-art-class'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This event has been cancelled.'), findsOneWidget);
    expect(find.text('Register attendance'), findsNothing);
  });

  testWidgets('completed event is handled without registration action',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EventDetailsScreen(eventId: 'completed-music-hour'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This event is completed.'), findsOneWidget);
    expect(find.text('Register attendance'), findsNothing);
  });
}
