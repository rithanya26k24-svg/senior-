class AttendanceRecord {
  const AttendanceRecord({
    required this.eventId,
    required this.userId,
    required this.checkedInAt,
  });

  final String eventId;
  final String userId;
  final DateTime checkedInAt;
}
