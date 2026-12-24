import 'package:flutter/material.dart';

import '../../features/attendance/presentation/attendance_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/reset_password_screen.dart';
import '../../features/calendar/presentation/calendar_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/help_support/presentation/help_support_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/organizer/presentation/organizer_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import 'app_routes.dart';

abstract final class AppRouter {
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    Widget page;

    switch (settings.name) {
      case AppRoutes.onboarding:
        page = const OnboardingScreen();
        break;
      case AppRoutes.login:
        page = const LoginScreen();
        break;
      case AppRoutes.register:
        page = const RegisterScreen();
        break;
      case AppRoutes.forgotPassword:
        page = const ForgotPasswordScreen();
        break;
      case AppRoutes.resetPassword:
        page = const ResetPasswordScreen();
        break;
      case AppRoutes.events:
        page = const EventsScreen();
        break;
      case AppRoutes.calendar:
        page = const CalendarScreen();
        break;
      case AppRoutes.attendance:
        page = const AttendanceScreen();
        break;
      case AppRoutes.notifications:
        page = const NotificationsScreen();
        break;
      case AppRoutes.organizer:
        page = const OrganizerScreen();
        break;
      case AppRoutes.profile:
        page = const ProfileScreen();
        break;
      case AppRoutes.settings:
        page = const SettingsScreen();
        break;
      case AppRoutes.helpSupport:
        page = const HelpSupportScreen();
        break;
      case AppRoutes.dashboard:
      default:
        page = const DashboardScreen();
    }

    return MaterialPageRoute<void>(
      builder: (_) => page,
      settings: settings,
    );
  }
}
