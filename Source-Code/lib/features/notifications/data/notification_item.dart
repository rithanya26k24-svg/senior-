class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.type,
    required this.read,
    this.eventId,
  });

  final String id;
  final String userId;
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationType type;
  final bool read;
  final String? eventId;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'userId': userId,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'type': type.name,
      'read': read,
      'eventId': eventId,
    };
  }

  factory NotificationItem.fromJson(Map<String, Object?> json) {
    return NotificationItem(
      id: json['id']! as String,
      userId: json['userId']! as String,
      title: json['title']! as String,
      message: json['message']! as String,
      createdAt: DateTime.parse(json['createdAt']! as String),
      type: NotificationType.values.firstWhere(
        (NotificationType type) => type.name == json['type'] as String,
      ),
      read: json['read'] as bool? ?? false,
      eventId: json['eventId'] as String?,
    );
  }

  NotificationItem copyWith({bool? read}) {
    return NotificationItem(
      id: id,
      userId: userId,
      title: title,
      message: message,
      createdAt: createdAt,
      type: type,
      read: read ?? this.read,
      eventId: eventId,
    );
  }
}

enum NotificationType {
  newEvent,
  attendanceConfirmed,
  eventUpdate,
  venueChange,
  cancellation,
  organizerAnnouncement,
}
