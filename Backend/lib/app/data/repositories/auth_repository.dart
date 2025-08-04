import 'dart:io';
import 'package:dio/dio.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/providers/api/api_client.dart';
import 'package:das_app/app/data/providers/api/dio_client.dart';
import 'package:das_app/app/data/providers/storage_provider.dart';
import 'package:das_app/app/core/utils/logger.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient(DioClient.dio);
  
  // Login
  Future<User?> login(String email, String password) async {
    try {
      final response = await _apiClient.login({
        'email': email,
        'password': password,
      });
      
      if (response.isSuccess && response.hasData) {
        if (response.hasToken) {
          await StorageProvider.saveToken(response.token!);
        }
        
        await StorageProvider.saveUser(response.data!);
        return response.data;
      }
      
      return null;
    } catch (e) {
      LoggerUtil.error('Login error: $e');
      return null;
    }
  }
  
  // Register
  Future<User?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    String? clientCode,
    String? clientBusinessName,
    String? themeColor,
    File? logoFile,
  }) async {
    try {
      final data = {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'role': role,
      };
      
      if (clientCode != null) data['clientCode'] = clientCode;
      if (clientBusinessName != null) data['clientBusinessName'] = clientBusinessName;
      if (themeColor != null) data['themeColor'] = themeColor;
      
      final response = await _apiClient.register(data, logo: logoFile);
      
      if (response.isSuccess && response.hasData) {
        if (response.hasToken) {
          await StorageProvider.saveToken(response.token!);
        }
        
        await StorageProvider.saveUser(response.data!);
        return response.data;
      }
      
      return null;
    } on DioException catch (e) {
      LoggerUtil.error('Register DioError: ${e.message}');
      return null;
    } catch (e) {
      LoggerUtil.error('Register error: $e');
      return null;
    }
  }
  
  // Toggle duty status
  Future<User?> toggleDutyStatus(bool isOnDuty) async {
    try {
      final response = await _apiClient.toggleDutyStatus({
        'isOnDuty': isOnDuty,
      });
      
      if (response.isSuccess && response.hasData) {
        await StorageProvider.saveUser(response.data!);
        return response.data;
      }
      
      return null;
    } catch (e) {
      LoggerUtil.error('Toggle duty status error: $e');
      return null;
    }
  }
  
  // Logout
  Future<bool> logout() async {
    try {
      return await StorageProvider.clearUserSession();
    } catch (e) {
      LoggerUtil.error('Logout error: $e');
      return false;
    }
  }
  
  // Get current user
  Future<User?> getCurrentUser() async {
    try {
      return await StorageProvider.getUser();
    } catch (e) {
      LoggerUtil.error('Get current user error: $e');
      return null;
    }
  }
  
  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      return await StorageProvider.isLoggedIn();
    } catch (e) {
      LoggerUtil.error('Is logged in error: $e');
      return false;
    }
  }
} 