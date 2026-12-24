import '../models/user.dart';
import '../routes/app_routes.dart';

abstract final class RolePermissions {
  static const Set<String> seniorCitizenRoutes = <String>{
    AppRoutes.seniorHome,
    AppRoutes.dashboard,
    AppRoutes.events,
    AppRoutes.calendar,
    AppRoutes.notifications,
    AppRoutes.profile,
  };

  static const Set<String> organizerRoutes = <String>{
    AppRoutes.organizerDashboard,
    AppRoutes.manageEvents,
    AppRoutes.attendees,
    AppRoutes.announcements,
    AppRoutes.profile,
  };

  static bool canAccess(UserRole role, String route) {
    if (role == UserRole.organizer) {
      return organizerRoutes.contains(route);
    }
    return seniorCitizenRoutes.contains(route);
  }

  static bool canAccessOrganizerFeature(UserRole role) {
    return role == UserRole.organizer;
  }
}
