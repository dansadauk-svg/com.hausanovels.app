import 'package:dio/dio.dart';

import '../auth/session_store.dart';
import '../config/app_config.dart';

class ApiClient {
  ApiClient(this._store)
      : dio = Dio(BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 25),
          headers: const {'Accept': 'application/json', 'X-HN-Device': 'android-native'},
        )) {
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await _store.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    }));
  }

  final SessionStore _store;
  final Dio dio;

  String messageFrom(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) return data['message'] as String;
      if (error.type == DioExceptionType.connectionTimeout || error.type == DioExceptionType.connectionError) {
        return 'Unable to connect. Check your internet and try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}

