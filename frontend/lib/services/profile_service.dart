import 'package:dio/dio.dart';
import 'api_client.dart';

class ProfileService {
  final Dio _dio = ApiClient().dio;

  Future<List<Map<String, dynamic>>> getLeaderboard({String sortBy = 'total_points'}) async {
    try {
      final response = await _dio.get('/leaderboard', queryParameters: {'sort': sortBy});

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

  Future<List<Map<String, dynamic>>> getHistory() async {
    try {
      final response = await _dio.get('/history');

      final data = response.data;

      if (data == null || data['history'] == null) {
        return [];
      }

      return List<Map<String, dynamic>>.from(
        data['history'],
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