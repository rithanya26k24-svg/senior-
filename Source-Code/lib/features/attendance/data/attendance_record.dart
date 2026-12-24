class AttendanceRecord {
  const AttendanceRecord({
    required this.eventId,
    required this.userId,
    required this.response,
    required this.checkedInAt,
    this.attended = false,
  });

  final String eventId;
  final String userId;
  final AttendanceResponse response;
  final DateTime checkedInAt;
  final bool attended;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'eventId': eventId,
      'userId': userId,
      'response': response.name,
      'checkedInAt': checkedInAt.toIso8601String(),
      'attended': attended,
    };
  }

  factory AttendanceRecord.fromJson(Map<String, Object?> json) {
    return AttendanceRecord(
      eventId: json['eventId']! as String,
      userId: json['userId']! as String,
      response: AttendanceResponse.values.firstWhere(
        (AttendanceResponse value) => value.name == json['response'] as String,
      ),
      checkedInAt: DateTime.parse(json['checkedInAt']! as String),
      attended: json['attended'] as bool? ?? false,
    );
  }

  AttendanceRecord copyWith({
    AttendanceResponse? response,
    DateTime? checkedInAt,
    bool? attended,
  }) {
    return AttendanceRecord(
      eventId: eventId,
      userId: userId,
      response: response ?? this.response,
      checkedInAt: checkedInAt ?? this.checkedInAt,
      attended: attended ?? this.attended,
    );
  }
}

enum AttendanceResponse {
  going,
  notGoing,
  maybe,
}
