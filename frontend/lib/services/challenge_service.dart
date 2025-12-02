import 'package:dio/dio.dart';
import 'api_client.dart';
import 'token_storage.dart';

class ChallengeService {
  final Dio _dio = ApiClient().dio;

  // -------------------------
  // GET PERSONAL CHALLENGE
  // -------------------------
  Future<Map<String, dynamic>> getPersonalChallenges(String userId) async {
    try {
      final response = await _dio.get('/challenges/personal',
          queryParameters: {'userId': userId}
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response != null && e.response!.statusCode == 404) {
        return {'error': e.response!.data['message'] ?? 'Personal challenge not found'};
      }
      return {'error': e.response?.data['message'] ?? e.message};
    }
  }

  // -------------------------
  // GET DAILY CHALLENGE
  // -------------------------
  Future<Map<String, dynamic>> getDailyChallenge() async {
    try {
      final response = await _dio.get('/challenges/daily');
      return response.data;
    } on DioException catch (e) {
      if (e.response != null && e.response!.statusCode == 404) {
        return {'error': e.response!.data['message'] ?? 'Daily challenge not found'};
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
}
