import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get baseUrl {
    // 1. If explicitly set in .env, use it
    final envUrl = dotenv.env['BASE_URL'];
    if (envUrl != null && envUrl.isNotEmpty) {
      return envUrl;
    }

    // 2. Platform-specific defaults
    if (kIsWeb) {
      return "http://localhost:4500/api";
    }

    if (Platform.isAndroid) {
      return "http://10.0.2.2:4500/api";
    }

    // iOS, macOS, Windows, Linux
    return "http://127.0.0.1:4500/api";
  }
}
