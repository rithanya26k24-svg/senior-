import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/features/events/data/event_model.dart';
import 'package:senior_sync/features/reminders/data/reminder_model.dart';
import 'package:senior_sync/features/reminders/data/reminder_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'senior_sync_reminder_permission': true,
    });
  });

  SeniorSyncEvent event() {
    final DateTime now = DateTime.now();
    return SeniorSyncEvent(
      id: 'reminder-event',
      title: 'Reminder Test Event',
      description: 'A reminder test event.',
      startTime: now.add(const Duration(days: 2)),
      endTime: now.add(const Duration(days: 2, hours: 1)),
      venue: 'Test Hall',
      address: 'Test Address',
      landmark: 'Test Landmark',
      organizerName: 'Test Organizer',
      organizerContact: 'not provided',
      capacity: 20,
      registeredCount: 0,
      registrationDeadline: now.add(const Duration(days: 1)),
      status: EventAvailabilityStatus.available,
      attendanceStatus: EventAttendanceStatus.notRegistered,
    );
  }

  test('schedules one-day-before reminder without duplicates', () async {
    final EventReminder? first =
        await LocalReminderService.instance.scheduleReminder(
      event: event(),
      offset: ReminderOffset.oneDayBefore,
    );
    final EventReminder? second =
        await LocalReminderService.instance.scheduleReminder(
      event: event(),
      offset: ReminderOffset.oneDayBefore,
    );
    final List<EventReminder> reminders =
        await LocalReminderService.instance.getRemindersForEvent(
      'reminder-event',
    );

    expect(first, isNotNull);
    expect(second, isNotNull);
    expect(reminders, hasLength(1));
    expect(
      first!.reminderTime.isBefore(first.eventStartTime),
      isTrue,
    );
  });

  test('schedules few-hours and custom reminders', () async {
    await LocalReminderService.instance.scheduleReminder(
      event: event(),
      offset: ReminderOffset.fewHoursBefore,
    );
    await LocalReminderService.instance.scheduleReminder(
      event: event(),
      offset: ReminderOffset.custom,
      customBefore: const Duration(minutes: 30),
    );
    final List<EventReminder> reminders =
        await LocalReminderService.instance.getRemindersForEvent(
      'reminder-event',
    );

    expect(reminders, hasLength(2));
  });

  test('cancels a reminder', () async {
    final EventReminder? reminder =
        await LocalReminderService.instance.scheduleReminder(
      event: event(),
      offset: ReminderOffset.oneDayBefore,
    );
    await LocalReminderService.instance.cancelReminder(reminder!.id);
    final List<EventReminder> reminders =
        await LocalReminderService.instance.getRemindersForEvent(
      'reminder-event',
    );

    expect(reminders, isEmpty);
  });

  test('reschedules reminder after event time changes', () async {
    final SeniorSyncEvent original = event();
    await LocalReminderService.instance.scheduleReminder(
      event: original,
      offset: ReminderOffset.oneDayBefore,
    );
    final SeniorSyncEvent changed = original.copyWith();
    final SeniorSyncEvent changedTime = SeniorSyncEvent(
      id: changed.id,
      title: changed.title,
      description: changed.description,
      startTime: original.startTime.add(const Duration(hours: 5)),
      endTime: original.endTime.add(const Duration(hours: 5)),
      venue: changed.venue,
      address: changed.address,
      landmark: changed.landmark,
      organizerName: changed.organizerName,
      organizerContact: changed.organizerContact,
      capacity: changed.capacity,
      registeredCount: changed.registeredCount,
      registrationDeadline: changed.registrationDeadline,
      status: changed.status,
      attendanceStatus: changed.attendanceStatus,
    );

    await LocalReminderService.instance.rescheduleAfterEventChange(changedTime);
    final List<EventReminder> reminders =
        await LocalReminderService.instance.getRemindersForEvent(
      'reminder-event',
    );

    expect(reminders, hasLength(1));
    expect(
      reminders.first.eventStartTime,
      changedTime.startTime,
    );
  });

  test('disabled reminder preferences prevent scheduling', () async {
    await LocalReminderService.instance.setEnabled(false);
    final EventReminder? reminder =
        await LocalReminderService.instance.scheduleReminder(
      event: event(),
      offset: ReminderOffset.fewHoursBefore,
    );

    expect(reminder, isNull);
  });

  test('past reminders are not scheduled', () async {
    final SeniorSyncEvent pastEvent = SeniorSyncEvent(
      id: 'past-event',
      title: 'Past Event',
      description: 'Past event.',
      startTime: DateTime.now().subtract(const Duration(hours: 1)),
      endTime: DateTime.now(),
      venue: 'Test Hall',
      address: 'Test Address',
      landmark: 'Test Landmark',
      organizerName: 'Test Organizer',
      organizerContact: 'not provided',
      capacity: 20,
      registeredCount: 0,
      registrationDeadline: DateTime.now().subtract(const Duration(hours: 2)),
      status: EventAvailabilityStatus.available,
      attendanceStatus: EventAttendanceStatus.notRegistered,
    );

    final EventReminder? reminder =
        await LocalReminderService.instance.scheduleReminder(
      event: pastEvent,
      offset: ReminderOffset.oneDayBefore,
    );

    expect(reminder, isNull);
  });
}
