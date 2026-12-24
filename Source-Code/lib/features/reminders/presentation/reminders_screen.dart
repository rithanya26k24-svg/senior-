import 'package:flutter/material.dart';

import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../events/data/event_model.dart';
import '../../events/data/event_service.dart';
import '../data/reminder_model.dart';
import '../data/reminder_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late Future<List<SeniorSyncEvent>> _eventsFuture;
  late Future<List<EventReminder>> _remindersFuture;
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _eventsFuture = LocalEventService.instance.getEvents();
      _remindersFuture = LocalReminderService.instance.getReminders();
      _permissionGranted = LocalReminderService.instance.permissionGranted;
    });
  }

  Future<void> _requestPermission() async {
    final bool granted =
        await LocalReminderService.instance.requestPermission();
    if (!mounted) return;
    setState(() {
      _permissionGranted = granted;
    });
  }

  String _formatTime(DateTime time) {
    return '${time.day}/${time.month} '
        '${time.minute.toString().padLeft(2, '0')}'
        '';
  }

  Future<void> _schedule(
    SeniorSyncEvent event,
    ReminderOffset offset,
  ) async {
    if (!LocalReminderService.instance.permissionGranted) {
      await _requestPermission();
    }
    await LocalReminderService.instance.scheduleReminder(
      event: event,
      offset: offset,
      customBefore:
          offset == ReminderOffset.custom ? const Duration(minutes: 30) : null,
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Event Reminders',
      body: FutureBuilder<List<SeniorSyncEvent>>(
        future: _eventsFuture,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<SeniorSyncEvent>> eventSnapshot,
        ) {
          if (eventSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<SeniorSyncEvent> events =
              eventSnapshot.data ?? <SeniorSyncEvent>[];
          return FutureBuilder<List<EventReminder>>(
            future: _remindersFuture,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<EventReminder>> reminderSnapshot,
            ) {
              final List<EventReminder> reminders =
                  reminderSnapshot.data ?? <EventReminder>[];
              return ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Notification permission',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _permissionGranted
                                ? 'Android notifications are enabled.'
                                : 'Permission is not enabled. Android system permission is required.',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _requestPermission,
                            child: const Text('Request permission'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (events.isEmpty)
                    const AppEmptyState(
                      icon: Icons.event_busy,
                      title: 'No events',
                      message:
                          'Reminders are available after events are created.',
                    )
                  else
                    for (final SeniorSyncEvent event in events)
                      if (event.status == EventAvailabilityStatus.available ||
                          event.status == EventAvailabilityStatus.unavailable)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  event.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Starts ${_formatTime(event.startTime)}',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: <Widget>[
                                    FilledButton(
                                      onPressed: () => _schedule(
                                        event,
                                        ReminderOffset.oneDayBefore,
                                      ),
                                      child: const Text('1 day before'),
                                    ),
                                    FilledButton(
                                      onPressed: () => _schedule(
                                        event,
                                        ReminderOffset.fewHoursBefore,
                                      ),
                                      child: const Text('3 hours before'),
                                    ),
                                    OutlinedButton(
                                      onPressed: () => _schedule(
                                        event,
                                        ReminderOffset.custom,
                                      ),
                                      child: const Text('Custom 30 min'),
                                    ),
                                  ],
                                ),
                                for (final EventReminder reminder
                                    in reminders.where(
                                  (EventReminder item) =>
                                      item.eventId == event.id,
                                ))
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            'Scheduled: '
                                            '${reminder.reminderTime}',
                                            style: const TextStyle(
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            await LocalReminderService.instance
                                                .cancelReminder(
                                              reminder.id,
                                            );
                                            _reload();
                                          },
                                          child: const Text('Cancel'),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                  const SizedBox(height: 16),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Platform note: Android exact reminders require notification and exact-alarm permissions. '
                        'Web and desktop builds do not provide verified OS notification scheduling.',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
