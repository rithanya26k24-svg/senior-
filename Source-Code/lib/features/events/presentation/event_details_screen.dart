import 'package:flutter/material.dart';

import '../../../shared/widgets/app_status_message.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/role_session_service.dart';
import '../../attendance/data/attendance_record.dart';
import '../../attendance/data/attendance_service.dart';
import '../data/event_model.dart';
import '../data/event_service.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({
    required this.eventId,
    super.key,
  });

  final String eventId;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  late Future<SeniorSyncEvent?> _eventFuture;
  bool _loadingAction = false;
  String? _message;
  AppStatusType _messageType = AppStatusType.success;
  AttendanceRecord? _attendanceRecord;

  @override
  void initState() {
    super.initState();
    _eventFuture = LocalEventService.instance.getEventById(widget.eventId);
    _loadAttendance();
  }

  Future<void> _loadAttendance() async {
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    final AttendanceRecord? record =
        await LocalAttendanceService.instance.getAttendance(
      eventId: widget.eventId,
      userId: userId,
    );
    if (mounted) {
      setState(() {
        _attendanceRecord = record;
      });
    }
  }

  void _reload() {
    setState(() {
      _eventFuture = LocalEventService.instance.getEventById(widget.eventId);
    });
    _loadAttendance();
  }

  Future<void> _setResponse(AttendanceResponse response) async {
    setState(() {
      _loadingAction = true;
      _message = null;
    });
    try {
      final String userId = RoleSessionService.instance.userId ??
          RoleSessionService.instance.email ??
          'demo-senior';
      await LocalAttendanceService.instance.setResponse(
        eventId: widget.eventId,
        userId: userId,
        response: response,
      );
      if (!mounted) return;
      setState(() {
        _message = response == AttendanceResponse.going
            ? 'Response saved: Going.'
            : response == AttendanceResponse.maybe
                ? 'Response saved: Maybe.'
                : 'Response saved: Not Going.';
        _messageType = response == AttendanceResponse.notGoing
            ? AppStatusType.warning
            : AppStatusType.success;
      });
      _reload();
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error.message.toString();
        _messageType = AppStatusType.error;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _message = 'Could not update attendance.';
        _messageType = AppStatusType.error;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingAction = false;
        });
      }
    }
  }

  Future<void> _cancelResponse() async {
    setState(() {
      _loadingAction = true;
      _message = null;
    });
    try {
      final String userId = RoleSessionService.instance.userId ??
          RoleSessionService.instance.email ??
          'demo-senior';
      await LocalAttendanceService.instance.cancelRegistration(
        eventId: widget.eventId,
        userId: userId,
      );
      if (!mounted) return;
      setState(() {
        _message = 'You have cancelled your attendance.';
        _messageType = AppStatusType.warning;
      });
      _reload();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _message = 'Could not cancel attendance.';
        _messageType = AppStatusType.error;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingAction = false;
        });
      }
    }
  }

  String _formatDate(DateTime value) {
    const List<String> weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const List<String> months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[value.weekday - 1]}, '
        '${value.day} ${months[value.month - 1]} ${value.year}';
  }

  String _formatTime(DateTime value) {
    final int hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final String suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:${value.minute.toString().padLeft(2, '0')} $suffix';
  }

  String _attendanceLabel(EventAttendanceStatus status) {
    switch (status) {
      case EventAttendanceStatus.notRegistered:
        return 'Not registered';
      case EventAttendanceStatus.pending:
        return 'Registration pending';
      case EventAttendanceStatus.confirmed:
        return 'Confirmed';
      case EventAttendanceStatus.attended:
        return 'Attended';
      case EventAttendanceStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Event details')),
      body: FutureBuilder<SeniorSyncEvent?>(
        future: _eventFuture,
        builder: (
          BuildContext context,
          AsyncSnapshot<SeniorSyncEvent?> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading event details...',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.error_outline, size: 72),
                    const SizedBox(height: 16),
                    const Text(
                      'Event details could not be loaded.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final SeniorSyncEvent? event = snapshot.data;
          if (event == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.event_busy, size: 72),
                    const SizedBox(height: 16),
                    const Text(
                      'This event is unavailable.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to events'),
                    ),
                  ],
                ),
              ),
            );
          }

          final bool registrationOpen =
              event.status == EventAvailabilityStatus.available &&
                  event.registeredCount < event.capacity &&
                  !event.registrationDeadline.isBefore(DateTime.now());

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.event, size: 96),
                ),
                const SizedBox(height: 16),
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                if (_message != null) ...<Widget>[
                  AppStatusMessage(
                    message: _message!,
                    type: _messageType,
                  ),
                  const SizedBox(height: 16),
                ],
                if (event.status == EventAvailabilityStatus.cancelled)
                  const AppStatusMessage(
                    message: 'This event has been cancelled.',
                    type: AppStatusType.error,
                  )
                else if (event.status == EventAvailabilityStatus.completed)
                  const AppStatusMessage(
                    message: 'This event is completed.',
                    type: AppStatusType.warning,
                  )
                else if (event.status == EventAvailabilityStatus.unavailable)
                  const AppStatusMessage(
                    message:
                        'Registration is unavailable because the event is full or unavailable.',
                    type: AppStatusType.warning,
                  )
                else
                  AppStatusMessage(
                    message:
                        'Attendance status: ${_attendanceLabel(event.attendanceStatus)}',
                    type: event.attendanceStatus ==
                            EventAttendanceStatus.confirmed
                        ? AppStatusType.success
                        : AppStatusType.warning,
                  ),
                const SizedBox(height: 16),
                _DetailCard(
                  items: <_DetailItem>[
                    _DetailItem(
                      Icons.calendar_today,
                      'Date',
                      _formatDate(event.startTime),
                    ),
                    _DetailItem(
                      Icons.schedule,
                      'Time',
                      '${_formatTime(event.startTime)} - '
                          '${_formatTime(event.endTime)}',
                    ),
                    _DetailItem(
                      Icons.place,
                      'Venue',
                      event.venue,
                    ),
                    _DetailItem(
                      Icons.map,
                      'Address',
                      event.address,
                    ),
                    _DetailItem(
                      Icons.near_me,
                      'Landmark',
                      event.landmark,
                    ),
                    _DetailItem(
                      Icons.person,
                      'Organizer',
                      event.organizerName,
                    ),
                    _DetailItem(
                      Icons.phone,
                      'Contact',
                      event.organizerContact,
                    ),
                    _DetailItem(
                      Icons.groups,
                      'Capacity',
                      '${event.registeredCount} of ${event.capacity} registered',
                    ),
                    _DetailItem(
                      Icons.timer,
                      'Registration deadline',
                      _formatDate(event.registrationDeadline),
                    ),
                    _DetailItem(
                      Icons.fact_check,
                      'Attendance',
                      _attendanceLabel(event.attendanceStatus),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (registrationOpen) ...<Widget>[
                  const Text(
                    'Your response',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton(
                          onPressed: _loadingAction
                              ? null
                              : () => _setResponse(
                                    AttendanceResponse.going,
                                  ),
                          child: const Text('Going'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _loadingAction
                              ? null
                              : () => _setResponse(
                                    AttendanceResponse.maybe,
                                  ),
                          child: const Text('Maybe'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _loadingAction
                          ? null
                          : () => _setResponse(
                                AttendanceResponse.notGoing,
                              ),
                      child: const Text('Not Going'),
                    ),
                  ),
                  if (_attendanceRecord != null) ...<Widget>[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _loadingAction ? null : _cancelResponse,
                      child: const Text('Cancel registration'),
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.reminders,
                  ),
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('Manage reminders'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailItem {
  const _DetailItem(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.items,
  });

  final List<_DetailItem> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: items.map((_DetailItem item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(item.icon, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.value,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
