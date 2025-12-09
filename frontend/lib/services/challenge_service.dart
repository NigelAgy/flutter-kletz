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
      final List<Map<String, dynamic>> challenges = (response.data as List)
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      return challenges;
    } on DioException catch (e) {
      print(e.toString());
      if (e.response != null && e.response!.statusCode == 404) {
        return [];
      }
      return [];
    }
  }

  // -------------------------
  // GET DAILY CHALLENGE
  // -------------------------
  Future<Map<String, dynamic>> getDailyChallenge(String userId) async {
    try {
      final response = await _dio.get('/challenges/daily',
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
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      } else {
        return [];
      }
    } on DioException catch (e) {
      if (e.response != null && e.response!.statusCode == 404) {
        return [];
      }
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
