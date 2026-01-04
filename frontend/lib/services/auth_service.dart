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

      // If we are here, status is 2xx (likely 200)
      return {
        'isRegistered': true,
        'isVerified': true,
        'verificationSent': response.data['verificationSent'] ?? false,
        'expiresAt': response.data['expires_at'],
      };
    } on DioException catch (e) {
      print(
        "🚨 AuthService DioException: ${e.type}, Status: ${e.response?.statusCode}",
      );
      print("   Response Data: ${e.response?.data}");

      if (e.response != null) {
        final statusCode = e.response!.statusCode;

        // 404: User not found -> Not registered
        if (statusCode == 404) {
          print("   -> 404: returning isRegistered: false");
          return {
            'isRegistered': false,
            'isVerified': false,
            'verificationSent': false,
            'error': e.response!.data['message'] ?? 'User not found',
          };
        }

        // 400: User exists but not verified? Or bad request.
        if (statusCode == 400) {
          print("   -> 400: returning isRegistered: true");
          return {
            'isRegistered': true,
            'isVerified': false,
            'verificationSent': false,
            'error': e.response!.data['message'] ?? 'User not verified',
          };
        }

        // 500 or others: Server error (e.g. email failed) -> Go to verify
        print("   -> $statusCode: returning shouldNavigateToVerify: true");
        return {
          'isRegistered': true,
          'shouldNavigateToVerify': true,
          'error': e.response!.data['message'] ?? 'Server error',
        };
      }

      // Complete network failure
      print("   -> No Response: returning isNetworkError: true");
      return {'error': _getNetworkErrorMessage(e), 'isNetworkError': true};
    }
  }

  // -------------------------
  // REGISTER
  // -------------------------
  Future<Map<String, dynamic>> register(
    String email,
    String username,
    DateTime birthdate,
  ) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'email': email,
          'username': username,
          'birthdate': birthdate.toIso8601String(),
        },
      );

      return {'verificationSent': response.data['verificationSent'] ?? false};
    } on DioException catch (e) {
      // If we have a response, it means we reached the server
      // This could be a validation error (400, 409) or server error (500)
      if (e.response != null) {
        // Validation errors - don't navigate, show error
        if (e.response!.statusCode == 400 || e.response!.statusCode == 409) {
          return {
            'error': e.response!.data['message'] ?? 'Registration failed',
            'verificationSent': false,
            'isNetworkError': false,
          };
        }
        // Server error (500, 503, etc.) - user might have been created
        // Navigate to verify page so user can request resend if needed
        return {
          'error': e.response!.data['message'] ?? 'Server error occurred',
          'verificationSent': false,
          'isNetworkError': false,
          'shouldNavigateToVerify': true,
        };
      }

      // No response means complete network failure (server down, timeout, etc.)
      // Don't navigate, show error
      return {
        'error': _getNetworkErrorMessage(e),
        'verificationSent': false,
        'isNetworkError': true,
      };
    }
  }

  String _getNetworkErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection and try again.';
      case DioExceptionType.connectionError:
        return 'Unable to connect to server. Please check your internet connection.';
      case DioExceptionType.badResponse:
        return 'Server error occurred. Please try again later.';
      default:
        return 'Network error occurred. Please check your connection and try again.';
    }
  }

  // -------------------------
  // VERIFY CODE
  // -------------------------
  Future<Map<String, dynamic>> verifyCode(String email, String code) async {
    try {
      final response = await _dio.post(
        '/auth/verify-code',
        data: {'email': email, 'code': code},
      );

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
  // RESEND CODE
  // -------------------------
  Future<Map<String, dynamic>> resendCode(String email) async {
    try {
      final response = await _dio.post(
        '/auth/resend-code',
        data: {'email': email},
      );
      return {'success': true, 'message': response.data['message']};
    } on DioException catch (e) {
      return {
        'success': false,
        'error': e.response?.data['message'] ?? 'Failed to resend code',
      };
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
      return {
        'error': e.response?.data['message'] ?? e.message,
        'statusCode': e.response?.statusCode,
      };
    }
  }
}
