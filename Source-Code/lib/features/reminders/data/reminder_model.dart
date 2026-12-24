enum ReminderOffset {
  oneDayBefore,
  fewHoursBefore,
  custom,
}

class EventReminder {
  const EventReminder({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventStartTime,
    required this.reminderTime,
    required this.offset,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final DateTime eventStartTime;
  final DateTime reminderTime;
  final ReminderOffset offset;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'eventStartTime': eventStartTime.toIso8601String(),
      'reminderTime': reminderTime.toIso8601String(),
      'offset': offset.name,
    };
  }

  factory EventReminder.fromJson(Map<String, Object?> json) {
    return EventReminder(
      id: json['id']! as String,
      eventId: json['eventId']! as String,
      eventTitle: json['eventTitle']! as String,
      eventStartTime: DateTime.parse(json['eventStartTime']! as String),
      reminderTime: DateTime.parse(json['reminderTime']! as String),
      offset: ReminderOffset.values.firstWhere(
        (ReminderOffset offset) => offset.name == json['offset'] as String,
      ),
    );
  }
}
