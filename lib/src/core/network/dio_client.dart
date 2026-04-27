import 'package:dio/dio.dart';
import 'package:travel_list/src/core/network/api_constants.dart';

import 'api_interceptor.dart';

class DioClient {
  DioClient._(); // prevent instantiation

  static final DioClient _instance = DioClient._();
  static DioClient get instance => _instance;

  late final Dio _dio;
  late final Dio _downloadDio;

  void initialize({String lang = ApiConstants.defaultLang}) {
    _dio = _buildDio(lang: lang);
    _downloadDio = _buildDio(
      lang: lang,
      receiveTimeout: ApiConstants.downloadTimeout,
    );
  }

  Dio get dio => _dio;
  Dio get downloadDio => _downloadDio;

  Dio _buildDio({
    required String lang,
    Duration? receiveTimeout,
  }) {
    final dio = Dio(
      BaseOptions(
          baseUrl: '${ApiConstants.baseUrl}/$lang',
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: receiveTimeout ?? ApiConstants.receiveTimeout,
          headers: {'Accept-Language': lang}),
    );

    dio.interceptors.addAll([
      ApiInterceptor(),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
      )
    ]);

    return dio;
  }
}
