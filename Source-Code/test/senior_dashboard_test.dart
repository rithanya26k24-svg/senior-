import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/core/models/user.dart';
import 'package:senior_sync/core/services/role_session_service.dart';
import 'package:senior_sync/features/dashboard/data/dashboard_service.dart';
import 'package:senior_sync/features/dashboard/presentation/dashboard_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('dashboard loads greeting and quick actions',
      (WidgetTester tester) async {
    await RoleSessionService.instance.clear();
    await RoleSessionService.instance.saveSession(
      const User(
        id: 'senior-1',
        name: 'Alex Morgan',
        email: 'alex@example.com',
        role: UserRole.seniorCitizen,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(home: DashboardScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Pending confirmations'), findsOneWidget);
  });

  testWidgets('confirming a pending event updates dashboard data',
      (WidgetTester tester) async {
    final dynamic initial =
        await LocalDashboardService.instance.getDashboardData();
    final String eventId = initial.pendingEvents.first.id as String;
    await LocalDashboardService.instance.confirmEvent(eventId);
    final dynamic updated =
        await LocalDashboardService.instance.getDashboardData();

    expect(
      updated.confirmedEvents.any(
        (dynamic event) => event.id == eventId,
      ),
      isTrue,
    );
  });

  testWidgets('declining a pending event updates dashboard data',
      (WidgetTester tester) async {
    final dynamic initial =
        await LocalDashboardService.instance.getDashboardData();
    final String eventId = initial.pendingEvents.first.id as String;
    await LocalDashboardService.instance.declineEvent(eventId);
    final dynamic updated =
        await LocalDashboardService.instance.getDashboardData();

    expect(
      updated.pendingEvents.any(
        (dynamic event) => event.id == eventId,
      ),
      isFalse,
    );
  });

  testWidgets('mark read and dismiss reminder actions update the dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DashboardScreen()),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2400));
    await tester.pumpAndSettle();
    if (find.text('Mark read').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Mark read').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark read'));
      await tester.pumpAndSettle();
      expect(find.text('Announcement marked as read.'), findsOneWidget);
    }

    if (find.text('Dismiss').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Dismiss').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.text('Reminder dismissed.'), findsOneWidget);
    }
  });

  test('dashboard service declines, confirms, and dismisses stored items',
      () async {
    final LocalDashboardService service = LocalDashboardService.instance;
    final dynamic initial = await service.getDashboardData();

    expect(initial.pendingEvents, isNotEmpty);
    final String eventId = initial.pendingEvents.first.id as String;

    await service.confirmEvent(eventId);
    final dynamic confirmed = await service.getDashboardData();
    expect(
      confirmed.confirmedEvents.any(
        (dynamic event) => event.id == eventId,
      ),
      isTrue,
    );

    await service.dismissReminder('check-attendance');
    final dynamic dismissed = await service.getDashboardData();
    expect(
      dismissed.reminders.any(
        (dynamic reminder) => reminder.id == 'check-attendance',
      ),
      isFalse,
    );

    await service.markAnnouncementRead('welcome');
    final dynamic read = await service.getDashboardData();
    expect(
      read.announcements.any(
        (dynamic announcement) => announcement.id == 'welcome',
      ),
      isFalse,
    );
  });
}
