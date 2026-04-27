class ApiConstants {
  ApiConstants._(); // prevent instantiation

  static const String baseUrl = 'https://www.travel.taipei/open-api';
  static const String defaultLang = 'zh';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration downloadTimeout = Duration(minutes: 5);
}
