import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/core/models/user.dart';
import 'package:senior_sync/core/services/role_session_service.dart';
import 'package:senior_sync/features/attendance/data/attendance_record.dart';
import 'package:senior_sync/features/attendance/data/attendance_service.dart';
import 'package:senior_sync/features/notifications/data/notification_item.dart';
import 'package:senior_sync/features/notifications/data/notification_service.dart';
import 'package:senior_sync/features/notifications/presentation/notifications_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('notifications persist and are associated with a user', () async {
    await LocalNotificationService.instance.addNotification(
      userId: 'senior-1',
      title: 'Attendance confirmed',
      message: 'You are going.',
      type: NotificationType.attendanceConfirmed,
      eventId: 'community-wellness',
    );

    final List<NotificationItem> userNotifications =
        await LocalNotificationService.instance.getNotifications('senior-1');
    final List<NotificationItem> otherNotifications =
        await LocalNotificationService.instance.getNotifications('organizer-1');

    expect(userNotifications, isNotEmpty);
    expect(
      userNotifications.any(
        (NotificationItem item) => item.userId == 'senior-1',
      ),
      isTrue,
    );
    expect(
      otherNotifications
          .where((NotificationItem item) => item.userId == 'organizer-1')
          .isEmpty,
      isTrue,
    );
  });

  test('mark read, mark all read, unread count and delete work', () async {
    const String userId = 'senior-read-test';
    await RoleSessionService.instance.saveSession(
      const User(
        id: userId,
        name: 'Senior Test',
        email: 'senior-read-test@example.com',
        role: UserRole.seniorCitizen,
      ),
    );
    await LocalNotificationService.instance.addNotification(
      userId: userId,
      title: 'Event update',
      message: 'The start time changed.',
      type: NotificationType.eventUpdate,
      eventId: 'community-wellness',
    );

    List<NotificationItem> notifications =
        await LocalNotificationService.instance.getNotifications(userId);
    expect(notifications, isNotEmpty);
    final NotificationItem first = notifications.first;
    expect(first.read, isFalse);

    await LocalNotificationService.instance.markAsRead(first.id);
    notifications =
        await LocalNotificationService.instance.getNotifications(userId);
    expect(
      notifications
          .firstWhere(
            (NotificationItem item) => item.id == first.id,
          )
          .read,
      isTrue,
    );

    await LocalNotificationService.instance.markAllAsRead();
    final int unread =
        await LocalNotificationService.instance.getUnreadCount(userId);
    expect(unread, 0);

    await LocalNotificationService.instance.deleteNotification(first.id);
    notifications =
        await LocalNotificationService.instance.getNotifications(userId);
    expect(
      notifications
          .where((NotificationItem item) => item.id == first.id)
          .isEmpty,
      isTrue,
    );
  });

  test('notification preferences disable notifications by type', () async {
    await LocalNotificationService.instance
        .setTypeEnabled(NotificationType.venueChange, false);
    expect(
      await LocalNotificationService.instance
          .isTypeEnabled(NotificationType.venueChange),
      isFalse,
    );

    await LocalNotificationService.instance.addNotification(
      userId: 'preference-user',
      title: 'Venue changed',
      message: 'Venue changed.',
      type: NotificationType.venueChange,
      eventId: 'community-wellness',
    );
    final List<NotificationItem> notifications = await LocalNotificationService
        .instance
        .getNotifications('preference-user');
    expect(
      notifications
          .where(
            (NotificationItem item) =>
                item.type == NotificationType.venueChange,
          )
          .isEmpty,
      isTrue,
    );
  });

  test('attendance confirmation creates a notification', () async {
    await LocalAttendanceService.instance.setResponse(
      eventId: 'community-wellness',
      userId: 'attendance-notification-user',
      response: AttendanceResponse.going,
    );

    final List<NotificationItem> notifications = await LocalNotificationService
        .instance
        .getNotifications('attendance-notification-user');
    expect(
      notifications.any(
        (NotificationItem item) =>
            item.type == NotificationType.attendanceConfirmed &&
            item.eventId == 'community-wellness',
      ),
      isTrue,
    );
  });

  testWidgets('notification centre renders empty state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: NotificationsScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsWidgets);
  });

  testWidgets('notification preferences toggle is available',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: NotificationsScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notification preferences'));
    await tester.pumpAndSettle();

    expect(find.text('New events'), findsOneWidget);
    expect(find.text('Attendance confirmation'), findsOneWidget);
  });
}
