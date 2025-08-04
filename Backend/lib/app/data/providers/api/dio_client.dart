import 'package:dio/dio.dart';
import 'package:das_app/app/core/values/app_constants.dart';
import 'package:das_app/app/data/providers/storage_provider.dart';
import 'package:flutter/foundation.dart';

class DioClient {
  static Dio get dio {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    // Add request interceptor for authentication token
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Get token from shared preferences
          final token = await StorageProvider.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            print('DIO ERROR: ${error.message}');
          }
          return handler.next(error);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print('DIO RESPONSE: ${response.statusCode}');
          }
          return handler.next(response);
        },
      ),
    );

    // Add logging interceptor for debugging
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
        ),
      );
    }

    return dio;
  }
} 