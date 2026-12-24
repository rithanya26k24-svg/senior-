import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_empty_state.dart';

class OrganizerDashboardScreen extends StatelessWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Organizer Dashboard',
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: ListTile(
                leading: Icon(Icons.event_available),
                title: Text('Events overview'),
                subtitle: Text('Review your scheduled community events'),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.groups),
                title: Text('Attendee overview'),
                subtitle: Text('View participant registrations'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ManageEventsScreen extends StatelessWidget {
  const ManageEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Manage Events',
      body: AppEmptyState(
        icon: Icons.event_note,
        title: 'No events to manage',
        message: 'Organized events will appear here.',
      ),
    );
  }
}

class AttendeesScreen extends StatelessWidget {
  const AttendeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Attendees',
      body: AppEmptyState(
        icon: Icons.groups,
        title: 'No attendees',
        message: 'Registered attendees will appear for each event.',
      ),
    );
  }
}

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Announcements',
      body: AppEmptyState(
        icon: Icons.campaign,
        title: 'No announcements',
        message: 'Organizer announcements will appear here.',
      ),
    );
  }
}
