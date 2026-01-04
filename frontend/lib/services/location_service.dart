import '../models/update_location_response.dart';
import 'api_client.dart';
import 'package:dio/dio.dart';

class LocationService {
  final Dio _dio = ApiClient().dio;

  Future<List<Map<String, dynamic>>> updateLocation(
    String userId,
    double lat,
    double lon,
    bool isDiscoverable,
  ) async {
    try {
      final response = await _dio.post(
        '/location',
        data: {
          'user_id': userId,
          'geom': {'lat': lat, 'lon': lon},
          'is_discoverable': isDiscoverable,
        },
      );

      // Dio automatically parses JSON, so response.data is a Map
      final res = UpdateLocationResponse.fromJson(response.data);

      if (res.success) {
        print('Location updated!');
        print(res);
        return [
          {
            'user_id': userId,
            'lat': lat,
            'lon': lon,
            'is_discoverable': isDiscoverable,
          },
        ];
      } else {
        print('Error: ${res.message}');
        return [];
      }
    } catch (e) {
      print('Exception: $e');
      return [];
    }
  }
}
