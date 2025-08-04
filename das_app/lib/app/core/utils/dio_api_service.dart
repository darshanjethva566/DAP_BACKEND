import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:get_storage/get_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:das_app/app/core/utils/api_service.dart';
import 'package:das_app/app/core/utils/api_exception.dart';

class DioApiService implements ApiService {
  final dio.Dio _dio;
  final String baseUrl;
  final _storage = GetStorage();
  final _tokenKey = 'auth_token';

  DioApiService({required this.baseUrl})
      : _dio = dio.Dio(dio.BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          contentType: 'application/json',
          responseType: dio.ResponseType.json,
          headers: {'Accept': 'application/json'},
        )) {
    // Initialize interceptors
    _addLoggerInterceptor();
    _addAuthInterceptor();
    
    // Set token if available
    final savedToken = token;
    if (savedToken != null) {
      _dio.options.headers['Authorization'] = 'Bearer $savedToken';
    }
  }

  // Add logger interceptor
  void _addLoggerInterceptor() {
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      compact: false,
      maxWidth: 90,
    ));
  }

  // Add auth interceptor
  void _addAuthInterceptor() {
    _dio.interceptors.add(dio.InterceptorsWrapper(
      onRequest: (options, handler) {
        final savedToken = token;
        if (savedToken != null) {
          options.headers['Authorization'] = 'Bearer $savedToken';
        }
        return handler.next(options);
      },
    ));
  }

  String? get token => _storage.read(_tokenKey);
  
  @override
  void setToken(String token) {
    _storage.write(_tokenKey, token);
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }
  
  void clearToken() {
    _storage.remove(_tokenKey);
    _dio.options.headers.remove('Authorization');
  }

  @override
  Future<dynamic> get(String endpoint) async {
    try {
      final response = await _dio.get(endpoint);
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  @override
  Future<dynamic> post(String endpoint, [dynamic data, dio.Options? options]) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        options: options,
      );
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  @override
  Future<dynamic> put(String endpoint, dynamic data) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  @override
  Future<dynamic> delete(String endpoint) async {
    try {
      final response = await _dio.delete(endpoint);
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  void _handleError(dio.DioException e) {
    print("DioError: ${e.type} - ${e.message}");
    print("Response data: ${e.response?.data}");
    
    final message = e.response?.data?['message'] ?? 
                   e.message ?? 
                   'An error occurred during the request';
    
    throw ApiException(message, data: e.response?.data);
  }
} 