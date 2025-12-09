import 'package:dio/dio.dart';
import 'api_client.dart';

class ChallengeService {
  final Dio _dio = ApiClient().dio;

  // -------------------------
  // GET PERSONAL CHALLENGES
  // -------------------------
  Future<List<Map<String, dynamic>>> getPersonalChallenges(
    String userId,
  ) async {
    try {
      final response = await _dio.get(
        '/challenges/personal',
        queryParameters: {'userId': userId},
      );

      // Check if response is successful
      if (response.statusCode != 200) {
        return [];
      }

      // Safely check and convert response data
      if (response.data == null) {
        return [];
      }

      // Handle case where response.data might be a Map (error response)
      if (response.data is Map) {
        // If it's a Map, it might be an error response
        if ((response.data as Map).containsKey('message')) {
          return [];
        }
        // If it's a single challenge object, wrap it in a list
        return [Map<String, dynamic>.from(response.data as Map)];
      }

      // Handle List response
      if (response.data is List) {
        return (response.data as List)
            .map((item) {
              if (item is Map) {
                return Map<String, dynamic>.from(item);
              } else {
                // If item is not a Map, try to convert it
                return Map<String, dynamic>.from({
                  'error': 'Invalid item format',
                });
              }
            })
            .where(
              (map) =>
                  !map.containsKey('error') ||
                  map['error'] != 'Invalid item format',
            )
            .toList();
      }

      return [];
    } on DioException catch (e) {
      print('Error fetching personal challenges: ${e.toString()}');
      if (e.response != null && e.response!.statusCode == 404) {
        return [];
      }
      return [];
    } catch (e) {
      print('Unexpected error in getPersonalChallenges: ${e.toString()}');
      return [];
    }
  }

  // -------------------------
  // GET DAILY CHALLENGE
  // -------------------------
  Future<Map<String, dynamic>> getDailyChallenge(String userId) async {
    try {
      final response = await _dio.get(
        '/challenges/daily',
        queryParameters: {'userId': userId},
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response != null && e.response!.statusCode == 404) {
        return {
          'error': e.response!.data['message'] ?? 'Daily challenge not found',
        };
      }
      return {'error': e.response?.data['message'] ?? e.message};
    }
  }

  // -------------------------
  // GET RANDOM CHALLENGES
  // -------------------------
  Future<List<Map<String, dynamic>>> getRandomChallenges() async {
    try {
      final response = await _dio.get('/challenges/random');

      // Check if response is successful
      if (response.statusCode != 200) {
        return [];
      }

      // Safely check and convert response data
      if (response.data == null) {
        return [];
      }

      // Handle case where response.data might be a Map (error response)
      if (response.data is Map) {
        // If it's a Map, it might be an error response
        if ((response.data as Map).containsKey('message')) {
          return [];
        }
        // If it's a single challenge object, wrap it in a list
        return [Map<String, dynamic>.from(response.data as Map)];
      }

      // Handle List response
      if (response.data is List) {
        return (response.data as List)
            .map((item) {
              if (item is Map) {
                return Map<String, dynamic>.from(item);
              } else {
                // If item is not a Map, try to convert it
                return Map<String, dynamic>.from({
                  'error': 'Invalid item format',
                });
              }
            })
            .where(
              (map) =>
                  !map.containsKey('error') ||
                  map['error'] != 'Invalid item format',
            )
            .toList();
      }

      return [];
    } on DioException catch (e) {
      print('Error fetching random challenges: ${e.toString()}');
      if (e.response != null && e.response!.statusCode == 404) {
        return [];
      }
      return [];
    } catch (e) {
      print('Unexpected error in getRandomChallenges: ${e.toString()}');
      return [];
    }
  }

  // -------------------------
  // COMPLETE CHALLENGE
  // -------------------------
  Future<bool> completeChallenge(String userChallengeId) async {
    try {
      final response = await _dio.post('/challenges/$userChallengeId/complete');

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to complete challenge: ${response.data}');
        return false;
      }
    } on DioException catch (e) {
      print('Error completing challenge: ${e.toString()}');
      return false;
    }
  }
}
