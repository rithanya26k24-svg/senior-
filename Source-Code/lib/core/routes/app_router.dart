import 'package:flutter/material.dart';

import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/reset_password_screen.dart';
import '../../features/help_support/presentation/help_support_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/reminders/presentation/reminders_screen.dart';
import '../../features/events/presentation/event_details_screen.dart';
import 'role_navigation_shell.dart';
import '../models/user.dart';
import '../services/role_permissions.dart';
import '../services/role_session_service.dart';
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
        if (_canAccess(settings.name)) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
        break;
      case AppRoutes.eventDetails:
        final Object? argument = settings.arguments;
        final String eventId = argument is String ? argument : '';
        page = EventDetailsScreen(eventId: eventId);
        break;
      case AppRoutes.calendar:
        if (_canAccess(settings.name)) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
        break;
      case AppRoutes.attendance:
        if (_isOrganizer()) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
        break;
      case AppRoutes.notifications:
        if (_canAccess(settings.name)) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
        break;
      case AppRoutes.organizer:
        if (_isOrganizer()) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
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
      case AppRoutes.reminders:
        page = const RemindersScreen();
        break;
      case AppRoutes.dashboard:
        page = const RoleNavigationShell();
        break;
      case AppRoutes.seniorHome:
        if (!_isOrganizer()) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
        break;
      case AppRoutes.organizerDashboard:
        if (_isOrganizer()) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
        break;
      case AppRoutes.manageEvents:
      case AppRoutes.attendees:
      case AppRoutes.announcements:
        if (_isOrganizer()) {
          page = const RoleNavigationShell();
        } else {
          page = const AccessDeniedScreen();
        }
        break;
      default:
        page = const AccessDeniedScreen();
        break;
    }

    return MaterialPageRoute<void>(
      builder: (_) => page,
      settings: settings,
    );
  }

  static bool _isOrganizer() {
    final UserRole role =
        RoleSessionService.instance.role ?? UserRole.seniorCitizen;
    return role == UserRole.organizer;
  }

  static bool _canAccess(String? route) {
    final UserRole role =
        RoleSessionService.instance.role ?? UserRole.seniorCitizen;
    return RolePermissions.canAccess(role, route ?? '');
  }
}

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Access unavailable')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.lock_outline, size: 72),
              SizedBox(height: 16),
              Text(
                'You do not have permission to view this feature.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
