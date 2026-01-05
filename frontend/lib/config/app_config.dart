import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String? _cachedBaseUrl;
  static String? _source;

  static String get baseUrl {
    if (_cachedBaseUrl != null) {
      return _cachedBaseUrl!;
    }

    // 1. If explicitly set in .env, use it
    final envUrl = dotenv.env['BASE_URL'];
    if (envUrl != null && envUrl.isNotEmpty) {
      _cachedBaseUrl = envUrl;
      _source = '.env file';
      debugPrint('🌐 BACKEND URL: $envUrl (from .env file)');
      return _cachedBaseUrl!;
    }

    // 2. Platform-specific defaults
    String defaultUrl;
    if (kIsWeb) {
      defaultUrl = "http://localhost:4500/api";
      _source = 'default (Web)';
    } else if (Platform.isAndroid) {
      // Use your computer's local IP for physical devices
      // If using emulator only, you could use "http://10.0.2.2:4500/api"
      defaultUrl = "http://192.168.1.252:4500/api";
      _source = 'default (Android)';
    } else if (Platform.isIOS) {
      // Use local IP for physical iOS devices
      defaultUrl = "http://192.168.1.252:4500/api";
      _source = 'default (iOS)';
    } else {
      defaultUrl = "http://127.0.0.1:4500/api";
      _source = 'default (Desktop)';
    }

    _cachedBaseUrl = defaultUrl;
    debugPrint('🌐 BACKEND URL: $defaultUrl (from $_source)');
    return _cachedBaseUrl!;
  }

  static String? get source => _source;
}
