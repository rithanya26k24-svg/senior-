import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/role_session_service.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../attendance/data/attendance_record.dart';
import '../../attendance/data/attendance_service.dart';
import '../../events/data/event_model.dart';
import '../../events/data/event_service.dart';

enum CalendarViewMode {
  month,
  week,
  day,
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _displayedMonth;
  late DateTime _selectedDate;
  CalendarViewMode _viewMode = CalendarViewMode.month;
  late Future<List<SeniorSyncEvent>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _displayedMonth = DateTime(now.year, now.month);
    _eventsFuture = LocalEventService.instance.getEvents();
  }

  void _reload() {
    setState(() {
      _eventsFuture = LocalEventService.instance.getEvents();
    });
  }

  void _changeMonth(int offset) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + offset,
      );
      _selectedDate = DateTime(
        _displayedMonth.year,
        _displayedMonth.month,
        1,
      );
    });
  }

  void _changeSelectedDay(int offset) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: offset));
      _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
    });
  }

  bool _sameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  String _monthName(int month) {
    const List<String> names = <String>[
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
    return names[month - 1];
  }

  int _daysInMonth(DateTime month) {
    return DateTime(month.year, month.month + 1, 0).day;
  }

  DateTime _startOfWeek(DateTime date) {
    return DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: date.weekday - 1));
  }

  List<SeniorSyncEvent> _eventsOnDate(
    List<SeniorSyncEvent> events,
    DateTime date,
  ) {
    return events
        .where(
          (SeniorSyncEvent event) => _sameDay(event.startTime, date),
        )
        .toList();
  }

  Future<AttendanceResponse?> _currentResponse(
    String eventId,
  ) async {
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    final AttendanceRecord? record =
        await LocalAttendanceService.instance.getAttendance(
      eventId: eventId,
      userId: userId,
    );
    return record?.response;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Calendar',
      body: FutureBuilder<List<SeniorSyncEvent>>(
        future: _eventsFuture,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<SeniorSyncEvent>> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading calendar...',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return AppEmptyState(
              icon: Icons.error_outline,
              title: 'Calendar unavailable',
              message: 'We could not load event dates.',
              action: FilledButton(
                onPressed: _reload,
                child: const Text('Try again'),
              ),
            );
          }
          final List<SeniorSyncEvent> events =
              snapshot.data ?? <SeniorSyncEvent>[];
          return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool wide = constraints.maxWidth >= 760;
              return RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView(
                  padding: EdgeInsets.all(wide ? 24 : 16),
                  children: <Widget>[
                    _CalendarControls(
                      title:
                          '${_monthName(_displayedMonth.month)} ${_displayedMonth.year}',
                      viewMode: _viewMode,
                      onPrevious: () => _changeSelectedDay(-1),
                      onNext: () => _changeSelectedDay(1),
                      onMonthPrevious: () => _changeMonth(-1),
                      onMonthNext: () => _changeMonth(1),
                      onViewModeChanged: (CalendarViewMode mode) {
                        setState(() {
                          _viewMode = mode;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_viewMode == CalendarViewMode.month)
                      _MonthGrid(
                        month: _displayedMonth,
                        selectedDate: _selectedDate,
                        events: events,
                        onDateSelected: (DateTime date) {
                          setState(() {
                            _selectedDate = date;
                          });
                        },
                        daysInMonth: _daysInMonth,
                      )
                    else if (_viewMode == CalendarViewMode.week)
                      _WeekStrip(
                        startDate: _startOfWeek(_selectedDate),
                        selectedDate: _selectedDate,
                        events: events,
                        onDateSelected: (DateTime date) {
                          setState(() {
                            _selectedDate = date;
                          });
                        },
                      )
                    else
                      _DayHeader(
                        date: _selectedDate,
                        onPrevious: () => _changeSelectedDay(-1),
                        onNext: () => _changeSelectedDay(1),
                      ),
                    const SizedBox(height: 24),
                    _SelectedDayEvents(
                      date: _selectedDate,
                      events: _eventsOnDate(events, _selectedDate),
                      currentResponse: _currentResponse,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CalendarControls extends StatelessWidget {
  const _CalendarControls({
    required this.title,
    required this.viewMode,
    required this.onPrevious,
    required this.onNext,
    required this.onMonthPrevious,
    required this.onMonthNext,
    required this.onViewModeChanged,
  });

  final String title;
  final CalendarViewMode viewMode;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onMonthPrevious;
  final VoidCallback onMonthNext;
  final ValueChanged<CalendarViewMode> onViewModeChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: onMonthPrevious,
                  icon: const Icon(Icons.chevron_left, size: 32),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: onMonthNext,
                  icon: const Icon(Icons.chevron_right, size: 32),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<CalendarViewMode>(
              segments: const <ButtonSegment<CalendarViewMode>>[
                ButtonSegment<CalendarViewMode>(
                  value: CalendarViewMode.month,
                  label: Text('Month'),
                ),
                ButtonSegment<CalendarViewMode>(
                  value: CalendarViewMode.week,
                  label: Text('Week'),
                ),
                ButtonSegment<CalendarViewMode>(
                  value: CalendarViewMode.day,
                  label: Text('Day'),
                ),
              ],
              selected: <CalendarViewMode>{viewMode},
              onSelectionChanged: (Set<CalendarViewMode> values) {
                onViewModeChanged(values.first);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selectedDate,
    required this.events,
    required this.onDateSelected,
    required this.daysInMonth,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<SeniorSyncEvent> events;
  final ValueChanged<DateTime> onDateSelected;
  final int Function(DateTime) daysInMonth;

  int _countOnDate(DateTime date) {
    return events
        .where(
          (SeniorSyncEvent event) =>
              event.startTime.year == date.year &&
              event.startTime.month == date.month &&
              event.startTime.day == date.day,
        )
        .length;
  }

  @override
  Widget build(BuildContext context) {
    const List<String> weekdays = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    final int firstWeekday = DateTime(month.year, month.month, 1).weekday;
    final int count = daysInMonth(month);
    final int leadingEmpty = firstWeekday - 1;
    final int totalCells = leadingEmpty + count;
    final int rows = ((totalCells + 6) ~/ 7);
    final int paddedCells = rows * 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: <Widget>[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 7,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
              ),
              itemBuilder: (BuildContext context, int index) {
                return Center(
                  child: Text(
                    weekdays[index],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              },
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: paddedCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemBuilder: (BuildContext context, int index) {
                final int dayOffset = index - leadingEmpty;
                if (dayOffset < 1 || dayOffset > count) {
                  return const SizedBox();
                }
                final DateTime date =
                    DateTime(month.year, month.month, dayOffset);
                final bool selected = date.year == selectedDate.year &&
                    date.month == selectedDate.month &&
                    date.day == selectedDate.day;
                final int eventCount = _countOnDate(date);

                return Semantics(
                  label:
                      '$dayOffset, $eventCount ${eventCount == 1 ? 'event' : 'events'}',
                  button: true,
                  child: InkWell(
                    onTap: () => onDateSelected(date),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : eventCount > 0
                                ? Theme.of(context).colorScheme.primaryContainer
                                : null,
                        borderRadius: BorderRadius.circular(12),
                        border: eventCount > 0
                            ? Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 2,
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '$dayOffset',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : null,
                            ),
                          ),
                          if (eventCount > 0)
                            Text(
                              '$eventCount',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.primary,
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
        ),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.startDate,
    required this.selectedDate,
    required this.events,
    required this.onDateSelected,
  });

  final DateTime startDate;
  final DateTime selectedDate;
  final List<SeniorSyncEvent> events;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: List<Widget>.generate(7, (int index) {
            final DateTime date = DateTime(
                startDate.year, startDate.month, startDate.day + index);
            final bool selected = date.year == selectedDate.year &&
                date.month == selectedDate.month &&
                date.day == selectedDate.day;
            final int count = events
                .where(
                  (SeniorSyncEvent event) =>
                      event.startTime.year == date.year &&
                      event.startTime.month == date.month &&
                      event.startTime.day == date.day,
                )
                .length;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: InkWell(
                  onTap: () => onDateSelected(date),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 96,
                    decoration: BoxDecoration(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          const <String>[
                            'M',
                            'T',
                            'W',
                            'T',
                            'F',
                            'S',
                            'S',
                          ][index],
                          style: TextStyle(
                            fontSize: 14,
                            color: selected
                                ? Theme.of(context).colorScheme.onPrimary
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Theme.of(context).colorScheme.onPrimary
                                : null,
                          ),
                        ),
                        if (count > 0)
                          Text(
                            '$count event${count == 1 ? '' : 's'}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.date,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime date;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    const List<String> names = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          children: <Widget>[
            IconButton(
              tooltip: 'Previous day',
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left, size: 32),
            ),
            Expanded(
              child: Text(
                '${names[date.weekday - 1]}, ${date.day}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: 'Next day',
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedDayEvents extends StatelessWidget {
  const _SelectedDayEvents({
    required this.date,
    required this.events,
    required this.currentResponse,
  });

  final DateTime date;
  final List<SeniorSyncEvent> events;
  final Future<AttendanceResponse?> Function(String eventId) currentResponse;

  String _formatDate(DateTime value) {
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
    return '${value.day} ${months[value.month - 1]} ${value.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          _formatDate(date),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (events.isEmpty)
          const AppEmptyState(
            icon: Icons.event_busy,
            title: 'No events',
            message: 'There are no events scheduled for this date.',
          )
        else
          Column(
            children: events.map((SeniorSyncEvent event) {
              return FutureBuilder<AttendanceResponse?>(
                future: currentResponse(event.id),
                builder: (
                  BuildContext context,
                  AsyncSnapshot<AttendanceResponse?> snapshot,
                ) {
                  final AttendanceResponse? response = snapshot.data;
                  final String attendanceLabel =
                      response == AttendanceResponse.going
                          ? 'Confirmed'
                          : response == AttendanceResponse.maybe
                              ? 'Maybe'
                              : response == AttendanceResponse.notGoing
                                  ? 'Not Going'
                                  : 'Attendance not set';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.eventDetails,
                          arguments: event.id,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: const Icon(Icons.event, size: 32),
                          title: Text(
                            event.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${event.venue}\n'
                            '${event.startTime.hour.toString().padLeft(2, '0')}:'
                            '${event.startTime.minute.toString().padLeft(2, '0')} - '
                            '${event.endTime.hour.toString().padLeft(2, '0')}:'
                            '${event.endTime.minute.toString().padLeft(2, '0')}\n'
                            '$attendanceLabel',
                            style: const TextStyle(fontSize: 16),
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
      ],
    );
  }
}
