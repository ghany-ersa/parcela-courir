import '../models/event.dart';
import 'api_client.dart';

class EventService {
  const EventService(this._api);

  final ApiClient _api;

  // GET /events?packageId=<id>
  Future<List<Event>> fetchEvents(String packageId) async {
    final response = await _api.get(
      ['events'],
      query: {'packageId': packageId},
    );

    return (response as List)
        .map((item) => Event.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // POST /events
  Future<Event> addEvent(Event event) async {
    final response = await _api.post(['events'], event.toJson());
    return Event.fromJson(response as Map<String, dynamic>);
  }
}