import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dio/dio.dart';
import 'api_exception.dart';

abstract class ApiService {
  void setToken(String token);
  Future<dynamic> get(String endpoint);
  Future<dynamic> post(String endpoint, [dynamic data, Options? options]);
  Future<dynamic> put(String endpoint, dynamic data);
  Future<dynamic> delete(String endpoint);
}

class ApiServiceImpl extends GetxService implements ApiService {
  final String baseUrl;
  final _storage = GetStorage();
  final _tokenKey = 'auth_token';

  ApiServiceImpl({required this.baseUrl});

  String? get token => _storage.read(_tokenKey);
  
  void setToken(String token) {
    _storage.write(_tokenKey, token);
  }
  
  void clearToken() {
    _storage.remove(_tokenKey);
  }
  
  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }
  
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final response = await http.get(url, headers: _headers);
      return _handleResponse(response);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>> post(String endpoint, [dynamic data, Options? options]) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final response = await http.post(
        url,
        headers: _headers,
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>> put(String endpoint, dynamic data) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final response = await http.put(
        url,
        headers: _headers,
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final response = await http.delete(url, headers: _headers);
      return _handleResponse(response);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }
  
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return json.decode(response.body);
      } catch (e) {
        // If response body is empty or not valid JSON
        return {'success': true, 'status': response.statusCode};
      }
    } else {
      if (response.statusCode == 401) {
        // Unauthorized - clear token and redirect to login
        clearToken();
        Get.offAllNamed('/login');
      }
      
      try {
        final errorData = json.decode(response.body);
        throw ApiException(
          errorData['message'] ?? 'Request failed',
          data: errorData,
        );
      } catch (e) {
        if (e is ApiException) {
          throw e;
        } else {
          throw ApiException(
            'Request failed with status: ${response.statusCode}',
          );
        }
      }
    }
  }
  
  void _handleError(dynamic error) {
    if (kDebugMode) {
      print('API Error: $error');
    }
    
    if (error is! ApiException) {
      throw ApiException(
        error.toString(),
      );
    }
  }
} 