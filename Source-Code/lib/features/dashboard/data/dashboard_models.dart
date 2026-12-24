enum DashboardEventStatus {
  pending,
  confirmed,
}

class DashboardEvent {
  const DashboardEvent({
    required this.id,
    required this.title,
    required this.location,
    required this.startTime,
    required this.status,
  });

  final String id;
  final String title;
  final String location;
  final DateTime startTime;
  final DashboardEventStatus status;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'location': location,
      'startTime': startTime.toIso8601String(),
      'status': status.name,
    };
  }

  factory DashboardEvent.fromJson(Map<String, Object?> json) {
    return DashboardEvent(
      id: json['id']! as String,
      title: json['title']! as String,
      location: json['location']! as String,
      startTime: DateTime.parse(json['startTime']! as String),
      status: DashboardEventStatus.values.firstWhere(
        (DashboardEventStatus status) =>
            status.name == json['status'] as String,
      ),
    );
  }

  DashboardEvent copyWith({DashboardEventStatus? status}) {
    return DashboardEvent(
      id: id,
      title: title,
      location: location,
      startTime: startTime,
      status: status ?? this.status,
    );
  }
}

class DashboardAnnouncement {
  const DashboardAnnouncement({
    required this.id,
    required this.title,
    required this.message,
  });

  final String id;
  final String title;
  final String message;
}

class DashboardReminder {
  const DashboardReminder({
    required this.id,
    required this.title,
    required this.time,
  });

  final String id;
  final String title;
  final DateTime time;
}

class SeniorDashboardData {
  const SeniorDashboardData({
    required this.todayEvents,
    required this.upcomingEvents,
    required this.weeklyEvents,
    required this.pendingEvents,
    required this.confirmedEvents,
    required this.announcements,
    required this.reminders,
  });

  final List<DashboardEvent> todayEvents;
  final List<DashboardEvent> upcomingEvents;
  final List<DashboardEvent> weeklyEvents;
  final List<DashboardEvent> pendingEvents;
  final List<DashboardEvent> confirmedEvents;
  final List<DashboardAnnouncement> announcements;
  final List<DashboardReminder> reminders;
}
