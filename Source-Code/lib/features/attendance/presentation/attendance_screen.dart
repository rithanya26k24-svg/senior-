import 'package:flutter/material.dart';

import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../core/services/role_session_service.dart';
import '../../events/data/event_model.dart';
import '../../events/data/event_service.dart';
import '../data/attendance_record.dart';
import '../data/attendance_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late Future<List<AttendanceRecord>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = _loadHistory();
  }

  Future<List<AttendanceRecord>> _loadHistory() {
    final String userId = RoleSessionService.instance.userId ??
        RoleSessionService.instance.email ??
        'demo-senior';
    return LocalAttendanceService.instance.getAttendanceForUser(userId);
  }

  void _refresh() {
    setState(() {
      _historyFuture = _loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Attendance',
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: FutureBuilder<List<AttendanceRecord>>(
          future: _historyFuture,
          builder: (
            BuildContext context,
            AsyncSnapshot<List<AttendanceRecord>> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const AppEmptyState(
                icon: Icons.error_outline,
                title: 'History unavailable',
                message: 'We could not load your attendance history.',
              );
            }
            final List<AttendanceRecord> records =
                snapshot.data ?? <AttendanceRecord>[];
            if (records.isEmpty) {
              return const AppEmptyState(
                icon: Icons.fact_check,
                title: 'No attendance history',
                message: 'Your event responses will appear here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final AttendanceRecord record = records[index];
                return FutureBuilder<SeniorSyncEvent?>(
                  future:
                      LocalEventService.instance.getEventById(record.eventId),
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<SeniorSyncEvent?> eventSnapshot,
                  ) {
                    final SeniorSyncEvent? event = eventSnapshot.data;
                    final String title =
                        event?.title ?? 'Event ${record.eventId}';
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.fact_check, size: 32),
                        title: Text(title),
                        subtitle: Text(
                          '${_responseLabel(record.response)}\n'
                          '${record.attended ? 'Attended' : 'Attendance not marked'}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _responseLabel(AttendanceResponse response) {
    switch (response) {
      case AttendanceResponse.going:
        return 'Going';
      case AttendanceResponse.notGoing:
        return 'Not Going';
      case AttendanceResponse.maybe:
        return 'Maybe';
    }
  }
}
