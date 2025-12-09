// lib/api_client.dart

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:frontend/services/token_storage.dart';

const String BASE_URL = "http://10.0.2.2:4500/api/auth";

typedef OnUnauthorizedCallback = void Function();

class ApiClient {
  late final Dio _dio;
  OnUnauthorizedCallback? onUnauthorized;

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: BASE_URL,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        validateStatus: (status) => true,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Automatically attach access token before sending
          final accessToken = await TokenStorage.getAccessToken();
          if (accessToken != null) {
            options.headers["Authorization"] = "Bearer $accessToken";
          }
          return handler.next(options);
        },

        onError: (error, handler) async {
          // Only refresh for unauthorized errors
          if (error.response?.statusCode == 401) {
            final refreshed = await _refreshToken();

            if (refreshed) {
              // Retry original request with new access token
              final newRequest = await _retryRequest(error.requestOptions);
              return handler.resolve(newRequest);
            } else {
              // Refresh failed → logout callback
              if (onUnauthorized != null) onUnauthorized!();
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Retry original request with updated Authorization header
  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final newAccessToken = await TokenStorage.getAccessToken();

    final newHeaders = Map<String, dynamic>.from(requestOptions.headers);
    if (newAccessToken != null) {
      newHeaders["Authorization"] = "Bearer $newAccessToken";
    }

    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: Options(
        method: requestOptions.method,
        headers: newHeaders,
      ),
    );
  }

  /// Refresh token logic
  Future<bool> _refreshToken() async {
    final refreshToken = await TokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final response = await _dio.post('/refresh', data: {
        'token': refreshToken,
      });

      final newAccess = response.data['accessToken'];
      final newRefresh = response.data['refreshToken'];

      if (newAccess != null && newRefresh != null) {
        await TokenStorage.saveTokens(newAccess, newRefresh);
        return true;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  // Manual way to set token if you want
  void setAuthToken(String? token) {
    if (token != null) {
      _dio.options.headers["Authorization"] = "Bearer $token";
    } else {
      _dio.options.headers.remove("Authorization");
    }
  }

  Dio get dio => _dio;

  Future<Response> uploadFile(
      String endpoint,
      File file, {
        String fieldName = "file",
        Map<String, dynamic>? data,
      }) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(
        file.path,
        filename: file.path.split(Platform.pathSeparator).last,
      ),
      if (data != null) ...data,
    });

    return _dio.post(endpoint, data: formData);
  }
}
