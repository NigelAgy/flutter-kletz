import 'package:dio/dio.dart';
import 'api_client.dart';

class ProfileService {
  final Dio _dio = ApiClient().dio;

  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    try {
      final response = await _dio.get('/leaderboard');

      final data = response.data;

      if (data == null || data['leaderboard'] == null) {
        return [];
      }

      return List<Map<String, dynamic>>.from(
        data['leaderboard'],
      );
    } on DioException catch (e) {
      print('Dio error fetching leaderboard: ${e.message}');
      return [];
    } catch (e) {
      print('Unexpected error: $e');
      return [];
    }
  }
}