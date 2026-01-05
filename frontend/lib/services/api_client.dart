// lib/api_client.dart

import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:frontend/services/token_storage.dart';

import 'package:frontend/config/app_config.dart';

String get BASE_URL => AppConfig.baseUrl;

typedef OnUnauthorizedCallback = void Function();

class ApiClient {
  late final Dio _dio;
  OnUnauthorizedCallback? onUnauthorized;
  Completer<bool>? _refreshCompleter;

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  ApiClient._internal() {
    print('🚀 Initializing ApiClient with BASE_URL: $BASE_URL');
    print('📍 Backend source: ${AppConfig.source ?? "unknown"}');

    _dio = Dio(
      BaseOptions(
        baseUrl: BASE_URL,
        connectTimeout: const Duration(seconds: 90),
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 90),
        headers: {"Content-Type": "application/json"},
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

          print('➡️ Sending request: ${options.method} ${options.path}');
          print('   Headers: ${options.headers}');
          if (options.data != null) print('   Data: ${options.data}');
          if (options.queryParameters.isNotEmpty)
            print('   Query: ${options.queryParameters}');
          return handler.next(options);
        },

        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          print(
            '❌ Error ${statusCode} for request ${error.requestOptions.path}',
          );
          if (error.response != null)
            print('   Response: ${error.response?.data}');

          // Prevent refresh loop
          if (statusCode == 401 &&
              !error.requestOptions.path.contains('auth/refresh')) {
            print('🔄 401 received, attempting token refresh...');

            // If a refresh is already in progress, wait for it
            if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
              print('⏳ Waiting for pending refresh...');
              final success = await _refreshCompleter!.future;
              if (success) {
                print('✅ Pending refresh succeeded, retrying request...');
                final newRequest = await _retryRequest(error.requestOptions);
                return handler.resolve(newRequest);
              } else {
                print('❌ Pending refresh failed.');
                return handler.next(error);
              }
            }

            _refreshCompleter = Completer<bool>();
            final refreshed = await _refreshToken();
            _refreshCompleter?.complete(refreshed);

            if (refreshed) {
              print('🔁 Token refreshed, retrying original request...');
              final newRequest = await _retryRequest(error.requestOptions);
              return handler.resolve(newRequest);
            } else {
              print('⚠️ Refresh failed, logging out');
              onUnauthorized?.call();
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

    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        "Authorization": "Bearer $newAccessToken",
      },
      responseType: requestOptions.responseType,
      contentType: requestOptions.contentType,
      followRedirects: requestOptions.followRedirects,
    );

    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  /// Refresh token logic
  Future<bool> _refreshToken() async {
    final refreshToken = await TokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      print('🔄 No refresh token available');
      return false;
    }

    try {
      print('🔄 Attempting token refresh...');
      final dio = Dio(BaseOptions(baseUrl: BASE_URL));
      final response = await dio.post(
        '/auth/refresh',
        data: {'token': refreshToken},
      );

      final newAccess = response.data['accessToken'];
      final newRefresh = response.data['refreshToken'];

      if (newAccess != null && newRefresh != null) {
        await TokenStorage.saveTokens(newAccess, newRefresh);
        print('✅ Token refreshed successfully');
        return true;
      }

      print('❌ Token refresh response missing tokens');
      return false;
    } catch (e) {
      print('❌ Token refresh failed: $e');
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
