import 'event_model.dart';

abstract interface class EventService {
  Future<List<SeniorSyncEvent>> getEvents();
  Future<SeniorSyncEvent?> getEventById(String id);
  Future<void> joinEvent(String eventId);
  Future<void> leaveEvent(String eventId);
}
