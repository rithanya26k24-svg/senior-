import 'attendance_record.dart';

abstract interface class AttendanceService {
  Future<List<AttendanceRecord>> getAttendanceForUser(String userId);
  Future<AttendanceRecord> checkIn({
    required String eventId,
    required String userId,
  });
  Future<void> checkOut({
    required String eventId,
    required String userId,
  });
}
