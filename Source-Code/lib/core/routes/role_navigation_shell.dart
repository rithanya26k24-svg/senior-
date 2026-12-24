import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/role_session_service.dart';
import '../../features/calendar/presentation/calendar_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/organizer/presentation/organizer_role_screens.dart';

class RoleNavigationShell extends StatefulWidget {
  const RoleNavigationShell({super.key});

  @override
  State<RoleNavigationShell> createState() => _RoleNavigationShellState();
}

class _RoleNavigationShellState extends State<RoleNavigationShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = RoleSessionService.instance.selectedIndex;
  }

  List<Widget> get _seniorPages {
    return const <Widget>[
      DashboardScreen(),
      EventsScreen(),
      CalendarScreen(),
      NotificationsScreen(),
      ProfileScreen(),
    ];
  }

  List<Widget> get _organizerPages {
    return const <Widget>[
      OrganizerDashboardScreen(),
      ManageEventsScreen(),
      AttendeesScreen(),
      AnnouncementsScreen(),
      ProfileScreen(),
    ];
  }

  Future<void> _selectIndex(int index) async {
    setState(() {
      _selectedIndex = index;
    });
    await RoleSessionService.instance.saveSelectedIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final UserRole role =
        RoleSessionService.instance.role ?? UserRole.seniorCitizen;
    final bool organizer = role == UserRole.organizer;
    final List<Widget> pages = organizer ? _organizerPages : _seniorPages;
    final int safeIndex = _selectedIndex < pages.length ? _selectedIndex : 0;
    final List<NavigationDestination> destinations = organizer
        ? const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note),
              label: 'Manage Events',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'Attendees',
            ),
            NavigationDestination(
              icon: Icon(Icons.campaign_outlined),
              selectedIcon: Icon(Icons.campaign),
              label: 'Announcements',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ]
        : const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Events',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Calendar',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'Notifications',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ];

    return PopScope(
      canPop: safeIndex == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && safeIndex != 0) {
          _selectIndex(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: safeIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: safeIndex,
          onDestinationSelected: _selectIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: destinations,
        ),
      ),
    );
  }
}
