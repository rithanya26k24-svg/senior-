import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/event_card.dart';
import '../data/event_model.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<SeniorSyncEvent> events = <SeniorSyncEvent>[
      SeniorSyncEvent(
        id: '1',
        title: 'Community Wellness',
        description: 'Gentle exercise and wellness activities.',
        startTime: DateTime.now().add(const Duration(days: 1)),
      ),
      SeniorSyncEvent(
        id: '2',
        title: 'Local History Walk',
        description: 'Explore the neighborhood with neighbors.',
        startTime: DateTime.now().add(const Duration(days: 3)),
      ),
    ];

    return AppScaffold(
      title: 'Events',
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Create event',
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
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
          );
        },
      ),
    );
  }
}
