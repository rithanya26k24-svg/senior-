import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/event_card.dart';
import '../data/event_model.dart';
import '../data/event_service.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late Future<List<SeniorSyncEvent>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _eventsFuture = LocalEventService.instance.getEvents();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Events',
      body: FutureBuilder<List<SeniorSyncEvent>>(
        future: _eventsFuture,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<SeniorSyncEvent>> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _eventsFuture = LocalEventService.instance.getEvents();
                  });
                },
                child: const Text('Try loading events again'),
              ),
            );
          }
          final List<SeniorSyncEvent> events =
              snapshot.data ?? <SeniorSyncEvent>[];
          if (events.isEmpty) {
            return const Center(child: Text('No events available'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (BuildContext context, int index) {
              final SeniorSyncEvent event = events[index];
              return EventCard(
                title: event.title,
                description: event.description,
                dateLabel:
                    '${event.startTime.day}/${event.startTime.month}/${event.startTime.year}',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.eventDetails,
                  arguments: event.id,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
