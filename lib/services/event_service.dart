import '../models/event.dart';
import 'api_client.dart';

class EventService {
  const EventService(this._api);

  final ApiClient _api;

  /// GET /events?packageId=
  Future<List<Event>> fetchEvents(String packageId) async {
    final json = await _api.get(['events'], query: {'packageId': packageId});
    return (json as List)
        .map((item) => Event.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST /events
  Future<Event> addEvent(Event event) async {
    final json = await _api.post(['events'], event.toJson());
    return Event.fromJson(json as Map<String, dynamic>);
  }
}
