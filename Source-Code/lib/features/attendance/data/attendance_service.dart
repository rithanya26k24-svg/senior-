import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../events/data/event_service.dart';
import '../../notifications/data/notification_item.dart';
import '../../notifications/data/notification_service.dart';
import 'attendance_record.dart';

abstract interface class AttendanceService {
  Future<List<AttendanceRecord>> getAttendanceForUser(String userId);
  Future<AttendanceRecord?> getAttendance({
    required String eventId,
    required String userId,
  });
  Future<AttendanceRecord> setResponse({
    required String eventId,
    required String userId,
    required AttendanceResponse response,
  });
  Future<void> cancelRegistration({
    required String eventId,
    required String userId,
  });
  Future<void> markAttended({
    required String eventId,
    required String userId,
  });
  Future<List<AttendanceRecord>> getAttendanceForEvent(String eventId);
  Map<AttendanceResponse, int> countResponses(
    List<AttendanceRecord> records,
  );
  Future<AttendanceRecord> checkIn({
    required String eventId,
    required String userId,
  });
  Future<void> checkOut({
    required String eventId,
    required String userId,
  });
}

class LocalAttendanceService implements AttendanceService {
  LocalAttendanceService._();

  static final LocalAttendanceService instance = LocalAttendanceService._();

  static const String _recordsKey = 'senior_sync_attendance_records';

  Future<List<AttendanceRecord>> _readRecords() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? stored = preferences.getString(_recordsKey);
    if (stored == null) {
      return <AttendanceRecord>[];
    }
    final List<Object?> decoded = jsonDecode(stored) as List<Object?>;
    return decoded
        .map(
          (Object? item) =>
              AttendanceRecord.fromJson(item! as Map<String, Object?>),
        )
        .toList();
  }

  Future<void> _writeRecords(List<AttendanceRecord> records) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _recordsKey,
      jsonEncode(
        records.map((AttendanceRecord record) => record.toJson()).toList(),
      ),
    );
  }

  @override
  Future<List<AttendanceRecord>> getAttendanceForUser(String userId) async {
    final List<AttendanceRecord> records = await _readRecords();
    return records
        .where((AttendanceRecord record) => record.userId == userId)
        .toList();
  }

  @override
  Future<AttendanceRecord?> getAttendance({
    required String eventId,
    required String userId,
  }) async {
    final List<AttendanceRecord> records = await _readRecords();
    for (final AttendanceRecord record in records) {
      if (record.eventId == eventId && record.userId == userId) {
        return record;
      }
    }
    return null;
  }

  @override
  Future<AttendanceRecord> setResponse({
    required String eventId,
    required String userId,
    required AttendanceResponse response,
  }) async {
    if (response == AttendanceResponse.going) {
      final dynamic event =
          await LocalEventService.instance.getEventById(eventId);
      if (event == null) {
        throw StateError('Event is unavailable.');
      }
      final int goingCount = (await getAttendanceForEvent(eventId))
          .where((AttendanceRecord record) =>
              record.userId != userId &&
              record.response == AttendanceResponse.going)
          .length;
      if (event.registeredCount + goingCount >= event.capacity) {
        throw StateError('Event capacity is full.');
      }
    }

    final List<AttendanceRecord> records = await _readRecords();
    final int existingIndex = records.indexWhere(
      (AttendanceRecord record) =>
          record.eventId == eventId && record.userId == userId,
    );
    final AttendanceRecord record = existingIndex >= 0
        ? records[existingIndex].copyWith(
            response: response,
            checkedInAt: DateTime.now(),
          )
        : AttendanceRecord(
            eventId: eventId,
            userId: userId,
            response: response,
            checkedInAt: DateTime.now(),
          );

    if (existingIndex >= 0) {
      records[existingIndex] = record;
    } else {
      records.add(record);
    }
    await _writeRecords(records);

    if (response == AttendanceResponse.going) {
      await LocalEventService.instance.joinEvent(eventId);
      await LocalNotificationService.instance.addNotification(
        userId: userId,
        title: 'Attendance confirmed',
        message: 'Your Going response was saved.',
        type: NotificationType.attendanceConfirmed,
        eventId: eventId,
      );
    } else if (response == AttendanceResponse.notGoing) {
      await LocalEventService.instance.leaveEvent(eventId);
    }
    return record;
  }

  @override
  Future<void> cancelRegistration({
    required String eventId,
    required String userId,
  }) async {
    await setResponse(
      eventId: eventId,
      userId: userId,
      response: AttendanceResponse.notGoing,
    );
  }

  @override
  Future<void> markAttended({
    required String eventId,
    required String userId,
  }) async {
    final List<AttendanceRecord> records = await _readRecords();
    final int index = records.indexWhere(
      (AttendanceRecord record) =>
          record.eventId == eventId && record.userId == userId,
    );
    if (index >= 0) {
      records[index] = records[index].copyWith(attended: true);
      await _writeRecords(records);
    }
  }

  @override
  Future<List<AttendanceRecord>> getAttendanceForEvent(String eventId) async {
    final List<AttendanceRecord> records = await _readRecords();
    return records
        .where((AttendanceRecord record) => record.eventId == eventId)
        .toList();
  }

  @override
  Map<AttendanceResponse, int> countResponses(
    List<AttendanceRecord> records,
  ) {
    final Map<AttendanceResponse, int> counts = <AttendanceResponse, int>{
      AttendanceResponse.going: 0,
      AttendanceResponse.notGoing: 0,
      AttendanceResponse.maybe: 0,
    };
    for (final AttendanceRecord record in records) {
      counts[record.response] = counts[record.response]! + 1;
    }
    return counts;
  }

  @override
  Future<AttendanceRecord> checkIn({
    required String eventId,
    required String userId,
  }) async {
    return setResponse(
      eventId: eventId,
      userId: userId,
      response: AttendanceResponse.going,
    );
  }

  @override
  Future<void> checkOut({
    required String eventId,
    required String userId,
  }) async {
    await cancelRegistration(eventId: eventId, userId: userId);
  }
}
