class SeniorSyncEvent {
  const SeniorSyncEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.venue,
    required this.address,
    required this.landmark,
    required this.organizerName,
    required this.organizerContact,
    required this.capacity,
    required this.registeredCount,
    required this.registrationDeadline,
    required this.status,
    required this.attendanceStatus,
  });

  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final String venue;
  final String address;
  final String landmark;
  final String organizerName;
  final String organizerContact;
  final int capacity;
  final int registeredCount;
  final DateTime registrationDeadline;
  final EventAvailabilityStatus status;
  final EventAttendanceStatus attendanceStatus;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'venue': venue,
      'address': address,
      'landmark': landmark,
      'organizerName': organizerName,
      'organizerContact': organizerContact,
      'capacity': capacity,
      'registeredCount': registeredCount,
      'registrationDeadline': registrationDeadline.toIso8601String(),
      'status': status.name,
      'attendanceStatus': attendanceStatus.name,
    };
  }

  factory SeniorSyncEvent.fromJson(Map<String, Object?> json) {
    return SeniorSyncEvent(
      id: json['id']! as String,
      title: json['title']! as String,
      description: json['description']! as String,
      startTime: DateTime.parse(json['startTime']! as String),
      endTime: DateTime.parse(json['endTime']! as String),
      venue: json['venue']! as String,
      address: json['address']! as String,
      landmark: json['landmark']! as String,
      organizerName: json['organizerName']! as String,
      organizerContact: json['organizerContact']! as String,
      capacity: json['capacity']! as int,
      registeredCount: json['registeredCount']! as int,
      registrationDeadline:
          DateTime.parse(json['registrationDeadline']! as String),
      status: EventAvailabilityStatus.values.firstWhere(
        (EventAvailabilityStatus status) =>
            status.name == json['status'] as String,
      ),
      attendanceStatus: EventAttendanceStatus.values.firstWhere(
        (EventAttendanceStatus status) =>
            status.name == json['attendanceStatus'] as String,
      ),
    );
  }

  SeniorSyncEvent copyWith({
    EventAvailabilityStatus? status,
    EventAttendanceStatus? attendanceStatus,
  }) {
    return SeniorSyncEvent(
      id: id,
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
      venue: venue,
      address: address,
      landmark: landmark,
      organizerName: organizerName,
      organizerContact: organizerContact,
      capacity: capacity,
      registeredCount: registeredCount,
      registrationDeadline: registrationDeadline,
      status: status ?? this.status,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
    );
  }
}

enum EventAvailabilityStatus {
  available,
  cancelled,
  completed,
  unavailable,
}

enum EventAttendanceStatus {
  notRegistered,
  pending,
  confirmed,
  attended,
  cancelled,
}
