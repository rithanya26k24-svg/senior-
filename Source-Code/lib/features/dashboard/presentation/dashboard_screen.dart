import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/role_session_service.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_status_message.dart';
import '../data/dashboard_models.dart';
import '../data/dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({
    required this.greeting,
    required this.name,
    required this.initials,
    required this.onProfile,
    required this.onNotifications,
  });

  final String greeting;
  final String name;
  final String initials;
  final VoidCallback onProfile;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            InkWell(
              onTap: onProfile,
              borderRadius: BorderRadius.circular(32),
              child: CircleAvatar(
                radius: 32,
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '$greeting,',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Notifications',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: onNotifications,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.wide,
    required this.onEvents,
    required this.onCalendar,
    required this.onNotifications,
    required this.onProfile,
    required this.onReminders,
  });

  final bool wide;
  final VoidCallback onEvents;
  final VoidCallback onCalendar;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final VoidCallback onReminders;

  @override
  Widget build(BuildContext context) {
    final List<_QuickAction> actions = <_QuickAction>[
      _QuickAction('Events', Icons.event, onEvents),
      _QuickAction('Calendar', Icons.calendar_month, onCalendar),
      _QuickAction('Notifications', Icons.notifications, onNotifications),
      _QuickAction('Profile', Icons.person, onProfile),
      _QuickAction('Reminders', Icons.alarm, onReminders),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Quick actions',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wide ? 5 : 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: wide ? 1.2 : 1.05,
          ),
          itemBuilder: (BuildContext context, int index) {
            final _QuickAction action = actions[index];
            return Card(
              child: InkWell(
                onTap: action.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(action.icon, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        action.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _QuickAction {
  const _QuickAction(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _EventList extends StatelessWidget {
  const _EventList({
    required this.events,
    this.compact = false,
  });

  final List<DashboardEvent> events;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: events.map((DashboardEvent event) {
        final String date = '${event.startTime.day}/${event.startTime.month} '
            '${event.startTime.hour.toString().padLeft(2, '0')}:'
            '${event.startTime.minute.toString().padLeft(2, '0')}';
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: ListTile(
              minVerticalPadding: compact ? 12 : 16,
              leading: const CircleAvatar(
                radius: 24,
                child: Icon(Icons.event, size: 26),
              ),
              title: Text(
                event.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '${event.location}\n$date',
                style: const TextStyle(fontSize: 16),
              ),
              isThreeLine: true,
              trailing: event.status == DashboardEventStatus.confirmed
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : const Icon(Icons.pending, color: Colors.orange),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.eventDetails,
                arguments: event.id,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PendingEventCard extends StatelessWidget {
  const _PendingEventCard({
    required this.event,
    required this.onConfirm,
    required this.onDecline,
  });

  final DashboardEvent event;
  final VoidCallback onConfirm;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final String date = '${event.startTime.day}/${event.startTime.month} '
        '${event.startTime.hour.toString().padLeft(2, '0')}:'
        '${event.startTime.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${event.location}  •  $date',
                style: const TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton(
                      onPressed: onConfirm,
                      child: const Text('Confirm'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onDecline,
                      child: const Text('Not attending'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.announcement,
    required this.onRead,
  });

  final DashboardAnnouncement announcement;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          leading: const Icon(Icons.campaign, size: 32),
          title: Text(
            announcement.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            announcement.message,
            style: const TextStyle(fontSize: 16),
          ),
          trailing: TextButton(
            onPressed: onRead,
            child: const Text('Mark read'),
          ),
        ),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.onDismiss,
  });

  final DashboardReminder reminder;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          leading: const Icon(Icons.alarm, size: 32),
          title: Text(
            reminder.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          trailing: TextButton(
            onPressed: onDismiss,
            child: const Text('Dismiss'),
          ),
        ),
      ),
    );
  }
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<SeniorDashboardData> _dashboardFuture;
  String? _actionMessage;
  bool _actionIsError = false;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = LocalDashboardService.instance.getDashboardData();
  }

  void _refresh() {
    setState(() {
      _dashboardFuture = LocalDashboardService.instance.getDashboardData();
      _actionMessage = null;
    });
  }

  Future<void> _confirmEvent(String eventId) async {
    try {
      await LocalDashboardService.instance.confirmEvent(eventId);
      if (!mounted) return;
      setState(() {
        _actionMessage = 'Event confirmed.';
        _actionIsError = false;
      });
      _refresh();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _actionMessage = 'Could not confirm this event.';
        _actionIsError = true;
      });
    }
  }

  Future<void> _declineEvent(String eventId) async {
    try {
      await LocalDashboardService.instance.declineEvent(eventId);
      if (!mounted) return;
      setState(() {
        _actionMessage = 'Event removed from pending confirmations.';
        _actionIsError = false;
      });
      _refresh();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _actionMessage = 'Could not update this event.';
        _actionIsError = true;
      });
    }
  }

  Future<void> _dismissReminder(String reminderId) async {
    await LocalDashboardService.instance.dismissReminder(reminderId);
    if (!mounted) return;
    setState(() {
      _actionMessage = 'Reminder dismissed.';
      _actionIsError = false;
    });
    _refresh();
  }

  Future<void> _markAnnouncementRead(String announcementId) async {
    await LocalDashboardService.instance.markAnnouncementRead(announcementId);
    if (!mounted) return;
    setState(() {
      _actionMessage = 'Announcement marked as read.';
      _actionIsError = false;
    });
    _refresh();
  }

  String get _greeting {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String get _displayName {
    final String? name = RoleSessionService.instance.name;
    if (name == null || name.trim().isEmpty) return 'Senior Citizen';
    return name.trim();
  }

  String get _initials {
    final List<String> parts =
        _displayName.split(RegExp(r'\s+')).where((String part) {
      return part.isNotEmpty;
    }).toList();
    if (parts.isEmpty) return 'SC';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SeniorSync'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<SeniorDashboardData>(
          future: _dashboardFuture,
          builder: (
            BuildContext context,
            AsyncSnapshot<SeniorDashboardData> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Loading dashboard...',
                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: AppEmptyState(
                  icon: Icons.error_outline,
                  title: 'Dashboard unavailable',
                  message: 'We could not load your dashboard information.',
                  action: FilledButton(
                    onPressed: _refresh,
                    child: const Text('Try again'),
                  ),
                ),
              );
            }

            final SeniorDashboardData data = snapshot.data ??
                const SeniorDashboardData(
                  todayEvents: <DashboardEvent>[],
                  upcomingEvents: <DashboardEvent>[],
                  weeklyEvents: <DashboardEvent>[],
                  pendingEvents: <DashboardEvent>[],
                  confirmedEvents: <DashboardEvent>[],
                  announcements: <DashboardAnnouncement>[],
                  reminders: <DashboardReminder>[],
                );

            return RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool wide = constraints.maxWidth >= 760;
                  final double horizontalPadding = wide ? 32 : 16;

                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      16,
                      horizontalPadding,
                      32,
                    ),
                    children: <Widget>[
                      _GreetingCard(
                        greeting: _greeting,
                        name: _displayName,
                        initials: _initials,
                        onProfile: () => Navigator.pushNamed(
                          context,
                          AppRoutes.profile,
                        ),
                        onNotifications: () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                      ),
                      if (_actionMessage != null) ...<Widget>[
                        const SizedBox(height: 16),
                        AppStatusMessage(
                          message: _actionMessage!,
                          type: _actionIsError
                              ? AppStatusType.error
                              : AppStatusType.success,
                        ),
                      ],
                      const SizedBox(height: 24),
                      _QuickActions(
                        wide: wide,
                        onEvents: () =>
                            Navigator.pushNamed(context, AppRoutes.events),
                        onCalendar: () =>
                            Navigator.pushNamed(context, AppRoutes.calendar),
                        onNotifications: () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                        onProfile: () =>
                            Navigator.pushNamed(context, AppRoutes.profile),
                        onReminders: () =>
                            Navigator.pushNamed(context, AppRoutes.reminders),
                      ),
                      const SizedBox(height: 24),
                      if (data.todayEvents.isNotEmpty)
                        _Section(
                          title: 'Today',
                          child: _EventList(events: data.todayEvents),
                        )
                      else
                        const _Section(
                          title: 'Today',
                          child: AppEmptyState(
                            icon: Icons.today,
                            title: 'No events today',
                            message: 'There is no scheduled activity today.',
                          ),
                        ),
                      const SizedBox(height: 24),
                      if (data.pendingEvents.isNotEmpty)
                        _Section(
                          title: 'Pending confirmations',
                          child: Column(
                            children: data.pendingEvents
                                .map(
                                  (DashboardEvent event) => _PendingEventCard(
                                    event: event,
                                    onConfirm: () => _confirmEvent(event.id),
                                    onDecline: () => _declineEvent(event.id),
                                  ),
                                )
                                .toList(),
                          ),
                        )
                      else
                        const _Section(
                          title: 'Pending confirmations',
                          child: AppEmptyState(
                            icon: Icons.task_alt,
                            title: 'No pending confirmations',
                            message: 'All invitations have been reviewed.',
                          ),
                        ),
                      const SizedBox(height: 24),
                      _Section(
                        title: 'Upcoming this week',
                        child: data.upcomingEvents.isEmpty
                            ? const AppEmptyState(
                                icon: Icons.event_available,
                                title: 'No upcoming events',
                                message:
                                    'New events will appear in this section.',
                              )
                            : _EventList(
                                events: data.upcomingEvents,
                                compact: true,
                              ),
                      ),
                      const SizedBox(height: 24),
                      _Section(
                        title: 'Weekly events',
                        child: data.weeklyEvents.isEmpty
                            ? const AppEmptyState(
                                icon: Icons.calendar_view_week,
                                title: 'Nothing planned this week',
                                message:
                                    'Check back when a new activity is added.',
                              )
                            : _EventList(
                                events: data.weeklyEvents,
                                compact: true,
                              ),
                      ),
                      const SizedBox(height: 24),
                      _Section(
                        title: 'Confirmed events',
                        child: data.confirmedEvents.isEmpty
                            ? const AppEmptyState(
                                icon: Icons.check_circle_outline,
                                title: 'No confirmed events',
                                message:
                                    'Confirmed activities will be listed here.',
                              )
                            : _EventList(
                                events: data.confirmedEvents,
                                compact: true,
                              ),
                      ),
                      const SizedBox(height: 24),
                      if (data.announcements.isNotEmpty ||
                          data.reminders.isNotEmpty)
                        _Section(
                          title: 'Announcements and reminders',
                          child: Column(
                            children: <Widget>[
                              for (final DashboardAnnouncement announcement
                                  in data.announcements)
                                _AnnouncementCard(
                                  announcement: announcement,
                                  onRead: () => _markAnnouncementRead(
                                    announcement.id,
                                  ),
                                ),
                              for (final DashboardReminder reminder
                                  in data.reminders)
                                _ReminderCard(
                                  reminder: reminder,
                                  onDismiss: () =>
                                      _dismissReminder(reminder.id),
                                ),
                            ],
                          ),
                        )
                      else
                        const _Section(
                          title: 'Announcements and reminders',
                          child: AppEmptyState(
                            icon: Icons.notifications_none,
                            title: 'You are all caught up',
                            message: 'No announcements or reminders remain.',
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
