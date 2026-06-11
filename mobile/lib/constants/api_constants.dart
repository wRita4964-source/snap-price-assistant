import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api',
  );

  static void debugPrintBaseUrl() {
    debugPrint('Using API_BASE_URL: $baseUrl');
  }
}
