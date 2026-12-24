import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../attendance/data/attendance_record.dart';
import '../../attendance/data/attendance_service.dart';
import '../../events/data/event_model.dart';
import '../../events/data/event_service.dart';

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

class AttendeesScreen extends StatefulWidget {
  const AttendeesScreen({super.key});

  @override
  State<AttendeesScreen> createState() => _AttendeesScreenState();
}

class _AttendeesScreenState extends State<AttendeesScreen> {
  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Attendees',
      body: FutureBuilder<List<SeniorSyncEvent>>(
        future: LocalEventService.instance.getEvents(),
        builder: (
          BuildContext context,
          AsyncSnapshot<List<SeniorSyncEvent>> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<SeniorSyncEvent> events =
              snapshot.data ?? <SeniorSyncEvent>[];
          if (events.isEmpty) {
            return const AppEmptyState(
              icon: Icons.groups,
              title: 'No attendees',
              message: 'Registered attendees will appear for each event.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: events.map((SeniorSyncEvent event) {
              return FutureBuilder<List<AttendanceRecord>>(
                future: LocalAttendanceService.instance
                    .getAttendanceForEvent(event.id),
                builder: (
                  BuildContext context,
                  AsyncSnapshot<List<AttendanceRecord>> recordSnapshot,
                ) {
                  final List<AttendanceRecord> records =
                      recordSnapshot.data ?? <AttendanceRecord>[];
                  final Map<AttendanceResponse, int> counts =
                      LocalAttendanceService.instance.countResponses(records);
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            event.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Going: ${counts[AttendanceResponse.going]}\n'
                            'Maybe: ${counts[AttendanceResponse.maybe]}\n'
                            'Not Going: '
                            '${counts[AttendanceResponse.notGoing]}\n'
                            'Registrations: ${records.length}',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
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
