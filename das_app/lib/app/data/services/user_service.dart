import 'package:get/get.dart';
import 'package:das_app/app/core/utils/api_service.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:dio/dio.dart' as dio;
import 'package:das_app/app/data/services/auth_service.dart';

class UserService {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();

  // Get all users for the current client
  Future<List<UserModel>> getUsersByClient() async {
    try {
      print('Fetching users for current client');
      print('User role: ${_authService.currentUser.value?.role}');
      
      // Debug - check if the user is a client
      if (_authService.currentUser.value?.role != 'client') {
        print('WARNING: Attempting to fetch client users but current user is not a client');
      }
      
      final response = await _apiService.get('auth/users');
      
      // Debug the response
      print('API Response for users: ${response.toString().substring(0, response.toString().length > 200 ? 200 : response.toString().length)}...');
      
      // Handle response - could be a dio.Response or a direct Map
      final responseData = response is dio.Response ? response.data : response;
      
      if (responseData['status'] == true && responseData['data'] != null) {
        final List<dynamic> usersData = responseData['data'];
        print('Successfully fetched ${usersData.length} users');
        
        // Map each item to a UserModel
        return usersData.map((userData) => UserModel.fromMap(userData)).toList();
      } else {
        print('Error fetching users: ${responseData['message']}');
        return [];
      }
    } catch (e) {
      print('Exception fetching users: $e');
      print('Current user information:');
      print('  ID: ${_authService.currentUser.value?.id}');
      print('  Role: ${_authService.currentUser.value?.role}');
      print('  Name: ${_authService.currentUser.value?.name}');
      
      return [];
    }
  }
} 