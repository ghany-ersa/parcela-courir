import '../models/courier.dart';
import 'api_client.dart';

class CourierService {
  const CourierService(this._api);

  final ApiClient _api;

  /// GET /couriers
  ///
  /// Not in the assignment's endpoint list: the placeholder API provides it so
  /// the courier dropdown has data. The shared server must offer it too.
  Future<List<Courier>> fetchCouriers() async {
    final json = await _api.get(['couriers']);
    return (json as List)
        .map((item) => Courier.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
