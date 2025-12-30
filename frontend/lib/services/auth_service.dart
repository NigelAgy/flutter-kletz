
import 'package:dio/dio.dart';

import 'api_client.dart';
import 'token_storage.dart';

class AuthService {
  final Dio _dio = ApiClient().dio;

  // -------------------------
  // AUTH EMAIL
  // -------------------------
  Future<Map<String, dynamic>> authEmail(String email) async {
    try {
      final response = await _dio.post('/auth/login', data: {'email': email});
      print(response.data);

      switch (response.statusCode) {
        case 200:
          return {
            'isRegistered': true,
            'isVerified': true,
            'verificationSent': response.data['verificationSent'] ?? false,
            'expiresAt': response.data['expires_at'],
          };

        case 400:
          return {
            'isRegistered': true,
            'isVerified': false,
            'verificationSent': false,
            'error': response.data['message'] ?? 'User not verified',
          };

        case 404:
          return {
            'isRegistered': false,
            'isVerified': false,
            'verificationSent': false,
            'error': response.data['message'] ?? 'User not found',
          };

        default:
          return {
            'error': response.data['message'] ?? 'Unexpected error',
            'statusCode': response.statusCode,
          };
      }
    } on DioException catch (e) {
      print(e.toString());
      return {'error': e.response?.data['message'] ?? e.message};
    }
  }

  // -------------------------
  // REGISTER
  // -------------------------
  Future<Map<String, dynamic>> register(
      String email, String username, DateTime birthdate) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'email': email,
        'username': username,
        'birthdate': birthdate.toIso8601String(),
      });

      return {
        'verificationSent': response.data['verificationSent'] ?? false,
      };
    } on DioException catch (e) {
      if (e.response != null &&
          (e.response!.statusCode == 400 || e.response!.statusCode == 409)) {
        return {
          'error': e.response!.data['message'],
          'verificationSent': false,
        };
      }
      return {'error': e.message};
    }
  }

  // -------------------------
  // VERIFY CODE
  // -------------------------
  Future<Map<String, dynamic>> verifyCode(String email, String code) async {
    try {
      final response =
      await _dio.post('/auth/verify-code', data: {'email': email, 'code': code});

      final accessToken = response.data['accessToken'];
      final refreshToken = response.data['refreshToken'];

      // SAVE TOKENS SECURELY
      await TokenStorage.saveTokens(accessToken, refreshToken);

      // UPDATE AUTH HEADER
      ApiClient().setAuthToken(accessToken);
      print(response.data['user']);
      return {
        'user': response.data['user'],
        'accessToken': accessToken,
        'refreshToken': refreshToken,
      };
    } on DioException catch (e) {
      return {'error': e.response?.data['message'] ?? 'Invalid code'};
    }
  }


  // -------------------------
  // LOGOUT
  // -------------------------
  Future<bool> logout() async {
    try {
      final refreshToken = await TokenStorage.getRefreshToken();
      if (refreshToken == null) return false;

      await _dio.post('/auth/logout', data: {'token': refreshToken});

      await TokenStorage.clearTokens();
      ApiClient().setAuthToken(null);

      return true;
    } catch (_) {
      return false;
    }
  }

  // -------------------------
  // GET ME
  // -------------------------
  Future<Map<String, dynamic>> me() async {
    try {
      final response = await _dio.get('/auth/me');
      return response.data;
    } on DioException catch (e) {
      return {'error': e.response?.data['message'] ?? e.message};
    }
  }
}
