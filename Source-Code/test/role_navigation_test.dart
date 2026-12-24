import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/core/models/user.dart';
import 'package:senior_sync/core/routes/app_routes.dart';
import 'package:senior_sync/core/routes/app_router.dart';
import 'package:senior_sync/core/services/role_permissions.dart';
import 'package:senior_sync/core/services/role_session_service.dart';
import 'package:senior_sync/core/routes/role_navigation_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('senior citizen has access only to senior navigation', () {
    expect(
      RolePermissions.canAccess(
        UserRole.seniorCitizen,
        AppRoutes.dashboard,
      ),
      isTrue,
    );
    expect(
      RolePermissions.canAccess(
        UserRole.seniorCitizen,
        AppRoutes.events,
      ),
      isTrue,
    );
    expect(
      RolePermissions.canAccess(
        UserRole.seniorCitizen,
        AppRoutes.manageEvents,
      ),
      isFalse,
    );
    expect(
      RolePermissions.canAccess(
        UserRole.seniorCitizen,
        AppRoutes.attendees,
      ),
      isFalse,
    );
  });

  test('organizer has access only to organizer navigation', () {
    expect(
      RolePermissions.canAccess(
        UserRole.organizer,
        AppRoutes.organizerDashboard,
      ),
      isTrue,
    );
    expect(
      RolePermissions.canAccess(
        UserRole.organizer,
        AppRoutes.manageEvents,
      ),
      isTrue,
    );
    expect(
      RolePermissions.canAccess(
        UserRole.organizer,
        AppRoutes.events,
      ),
      isFalse,
    );
  });

  testWidgets('senior citizen is blocked from organizer route',
      (WidgetTester tester) async {
    await RoleSessionService.instance.clear();
    await RoleSessionService.instance.saveSession(
      const User(
        id: 'senior-1',
        name: 'Alex',
        email: 'alex@example.com',
        role: UserRole.seniorCitizen,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRouter.generateRoute,
        initialRoute: AppRoutes.manageEvents,
      ),
    );
    await tester.pump();

    expect(find.text('Access unavailable'), findsOneWidget);
  });

  testWidgets('organizer navigation shows organizer menu',
      (WidgetTester tester) async {
    await RoleSessionService.instance.clear();
    await RoleSessionService.instance.saveSession(
      const User(
        id: 'organizer-1',
        name: 'Morgan',
        email: 'morgan@example.com',
        role: UserRole.organizer,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: RoleNavigationShell(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Manage Events'), findsOneWidget);
    expect(find.text('Attendees'), findsOneWidget);
    expect(find.text('Announcements'), findsOneWidget);
    expect(find.text('Profile'), findsWidgets);
  });

  testWidgets('senior citizen navigation shows senior menu',
      (WidgetTester tester) async {
    await RoleSessionService.instance.clear();
    await RoleSessionService.instance.saveSession(
      const User(
        id: 'senior-1',
        name: 'Alex',
        email: 'alex@example.com',
        role: UserRole.seniorCitizen,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: RoleNavigationShell(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Events'), findsWidgets);
    expect(find.text('Calendar'), findsWidgets);
    expect(find.text('Notifications'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });

  test('selected navigation index persists', () async {
    await RoleSessionService.instance.clear();
    await RoleSessionService.instance.saveSelectedIndex(3);
    await RoleSessionService.instance.initialize();

    expect(RoleSessionService.instance.selectedIndex, 3);
  });
}
