import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/core/services/role_session_service.dart';
import 'package:senior_sync/features/attendance/data/attendance_record.dart';
import 'package:senior_sync/features/attendance/data/attendance_service.dart';
import 'package:senior_sync/features/events/data/event_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('attendance response prevents duplicate registrations', () async {
    const String userId = 'senior-user-1';
    const String eventId = 'board-games';
    final LocalAttendanceService service = LocalAttendanceService.instance;

    await service.setResponse(
      eventId: eventId,
      userId: userId,
      response: AttendanceResponse.going,
    );
    await service.setResponse(
      eventId: eventId,
      userId: userId,
      response: AttendanceResponse.maybe,
    );
    await service.setResponse(
      eventId: eventId,
      userId: userId,
      response: AttendanceResponse.going,
    );

    final List<AttendanceRecord> history =
        await service.getAttendanceForUser(userId);
    expect(history.length, 1);
    expect(history.single.response, AttendanceResponse.going);
  });

  test('attendance responses are associated with user and event', () async {
    final LocalAttendanceService service = LocalAttendanceService.instance;
    await service.setResponse(
      eventId: 'community-wellness',
      userId: 'senior-user-2',
      response: AttendanceResponse.maybe,
    );

    final AttendanceRecord? record = await service.getAttendance(
      eventId: 'community-wellness',
      userId: 'senior-user-2',
    );
    expect(record, isNotNull);
    expect(record!.eventId, 'community-wellness');
    expect(record.userId, 'senior-user-2');
  });

  test('changing Going to Not Going cancels registration', () async {
    final LocalAttendanceService service = LocalAttendanceService.instance;
    await service.setResponse(
      eventId: 'community-wellness',
      userId: 'senior-user-3',
      response: AttendanceResponse.going,
    );
    await service.cancelRegistration(
      eventId: 'community-wellness',
      userId: 'senior-user-3',
    );

    final AttendanceRecord? record = await service.getAttendance(
      eventId: 'community-wellness',
      userId: 'senior-user-3',
    );
    expect(record!.response, AttendanceResponse.notGoing);
  });

  test('event capacity prevents a duplicate Going response', () async {
    final LocalAttendanceService service = LocalAttendanceService.instance;
    final dynamic event =
        await LocalEventService.instance.getEventById('history-walk');

    expect(event.registeredCount, event.capacity);
    await expectLater(
      service.setResponse(
        eventId: 'history-walk',
        userId: 'senior-user-full',
        response: AttendanceResponse.going,
      ),
      throwsStateError,
    );
  });

  test('organizer statistics count response totals', () async {
    final LocalAttendanceService service = LocalAttendanceService.instance;
    await service.setResponse(
      eventId: 'community-wellness',
      userId: 'senior-user-a',
      response: AttendanceResponse.going,
    );
    await service.setResponse(
      eventId: 'community-wellness',
      userId: 'senior-user-b',
      response: AttendanceResponse.maybe,
    );
    await service.setResponse(
      eventId: 'community-wellness',
      userId: 'senior-user-c',
      response: AttendanceResponse.notGoing,
    );

    final List<AttendanceRecord> records =
        await service.getAttendanceForEvent('community-wellness');
    final Map<AttendanceResponse, int> counts = service.countResponses(records);

    expect(counts[AttendanceResponse.going], 1);
    expect(counts[AttendanceResponse.maybe], 1);
    expect(counts[AttendanceResponse.notGoing], 1);
  });

  test('attendance history persists across service reads', () async {
    final LocalAttendanceService service = LocalAttendanceService.instance;
    await service.setResponse(
      eventId: 'board-games',
      userId: 'persistent-senior',
      response: AttendanceResponse.going,
    );
    await RoleSessionService.instance.initialize();

    final List<AttendanceRecord> history =
        await service.getAttendanceForUser('persistent-senior');
    expect(history, hasLength(1));
  });
}
