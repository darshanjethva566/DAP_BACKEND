/*
 * AuthService handles all authentication-related functionality.
 * 
 * Image Upload Process:
 * 1. When registering a client, a logo image can be uploaded with the registration
 * 2. The logo file is sent as part of a multipart form request using Dio's FormData
 * 3. The server receives the image file and stores it
 * 4. The image path is saved in the database and associated with the client account
 * 
 * The API call uses Content-Type: multipart/form-data to handle both text fields
 * and the binary image file upload in a single request.
 */

import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:das_app/app/core/utils/api_service.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:das_app/app/core/utils/dio_api_service.dart';
import 'package:das_app/app/core/utils/api_exception.dart';
import 'dart:convert';
import 'package:http_parser/http_parser.dart';

class AuthService extends GetxService {
  final ApiService _apiService;
  final GetStorage _storage = GetStorage();
  final _userKey = 'user_data';
  
  AuthService({required ApiService apiService}) : _apiService = apiService;
  
  Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  
  @override
  void onInit() {
    super.onInit();
    _loadCurrentUser();
  }
  
  void _loadCurrentUser() {
    final userData = _storage.read(_userKey);
    if (userData != null) {
      try {
        currentUser.value = UserModel.fromJson(userData);
        
        // Force update user role from storage if available
        final savedRole = _storage.read('user_role');
        if (savedRole != null && currentUser.value != null) {
          print("Loading user with role from storage: $savedRole");
          // Create a new instance with the corrected role if needed
          if (currentUser.value!.role != savedRole) {
            currentUser.value = currentUser.value!.copyWith(role: savedRole);
            // Update the stored user model with the correct role
            _storage.write(_userKey, currentUser.value!.toJson());
          }
        }
      } catch (e) {
        print("Error loading current user: $e");
        currentUser.value = null;
      }
    }
  }
  
  Future<void> login(String email, String password) async {
    try {
      print("DEBUG AUTH SERVICE: Starting login for $email");
      final response = await _apiService.post('/auth/login', {
        'email': email,
        'password': password,
      });
      
      print("DEBUG AUTH SERVICE: Login response received");
      final responseData = _extractResponseData(response);
      
      if (responseData['status'] == true) {
        print("DEBUG AUTH SERVICE: Login successful, saving user data");
        
        // Debug the raw user data
        final userData = responseData['data'];
        if (userData != null) {
          print("DEBUG AUTH SERVICE: Raw user data from API:");
          print("Role from API: ${userData['role']}");
        }
        
        await _saveUserData(responseData);
        
        // Verify role was saved correctly
        print("DEBUG AUTH SERVICE: After saving, current user role: ${currentUser.value?.role}");
        print("DEBUG AUTH SERVICE: isClient = ${currentUser.value?.role == 'client'}");
      } else {
        print("DEBUG AUTH SERVICE: Login failed with status false");
        throw ApiException(responseData['message'] ?? 'Login failed');
      }
    } catch (e) {
      print("DEBUG AUTH SERVICE: Login error: $e");
      _handleRequestError(e);
    }
  }
  
  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String clientCode,
  }) async {
    try {
      print("===== STARTING USER REGISTRATION =====");
      print("Connecting user to client code: $clientCode");
      
      final response = await _apiService.post('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'role': 'user',
        'clientCode': clientCode,
      });
      
      final responseData = _extractResponseData(response);
      
      if (responseData['status'] == true) {
        print("User registration successful!");
        await _saveUserData(responseData);
      } else {
        print("User registration failed: ${responseData['message']}");
        throw ApiException(responseData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      print("User registration error: $e");
      _handleRequestError(e);
    }
  }
  
  Future<void> registerClient({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? clientCode,
    required Map<String, dynamic> businessDetails,
  }) async {
    try {
      print("===== STARTING CLIENT REGISTRATION =====");
      
      // Check if logoUrl is a file path that exists on the device
      String? logoPath = businessDetails['logoUrl'] as String?;
      File? logoFile;
      bool useDefaultLogo = true; // Default to using server default logo
      
      print("Logo path from businessDetails: $logoPath");
      
      // Only try to use the logo file if a path was provided
      if (logoPath != null && logoPath.isNotEmpty) {
        try {
          final file = File(logoPath);
          
          // Verify file exists and has content
          final fileExists = await file.exists(); 
          final fileSize = fileExists ? await file.length() : 0;
          
          print("File path check - exists: $fileExists, size: $fileSize bytes");
          
          if (fileExists && fileSize > 0) {
            logoFile = file;
            useDefaultLogo = false; // We have a valid file, don't use default
            print("Valid logo file found at: $logoPath ($fileSize bytes)");
          } else {
            print("Logo file exists=$fileExists, but size=$fileSize bytes");
          }
        } catch (e) {
          print("Error accessing logo file: $e");
        }
      } else {
        print("No logo path provided, will use default logo");
      }
      
      print("Creating form data with fields...");
      
      // Create form data for multipart upload
      final formData = dio.FormData.fromMap({
        'name': name,
        'email': email,
        'password': password,
        'role': 'client',
        'phone': phone ?? '',
        'clientCode': clientCode ?? 'AUTO_${DateTime.now().millisecondsSinceEpoch}',
        'clientBusinessName': businessDetails['businessName'],
        'themeColor': businessDetails['themeColor'],
        // Add other business details
        'businessStartTime': businessDetails['businessStartTime'],
        'appointmentDuration': businessDetails['appointmentDuration'],
        'businessType': businessDetails['businessType'],
        'businessAddress': businessDetails['businessAddress'],
        'appointmentLimit': businessDetails['appointmentLimit'],
        // Let the server know to use default logo
        'useDefaultLogo': useDefaultLogo.toString(),
      });
      
      // Add the logo file if it exists
      if (logoFile != null) {
        final fileName = logoFile.path.split('/').last;
        print("Adding logo file to upload: $fileName (from ${logoFile.path})");
        
        try {
          final multipartFile = await dio.MultipartFile.fromFile(
            logoFile.path,
            filename: fileName,
          );
          
          print("Created MultipartFile - size: ${await logoFile.length()} bytes");
          
          formData.files.add(MapEntry('logo', multipartFile));
          print("Successfully added logo file to form data");
        } catch (e) {
          print("Error creating MultipartFile: $e");
          useDefaultLogo = true;
          formData.fields.add(MapEntry('useDefaultLogo', 'true'));
        }
      }
      
      print("Sending registration request to server...");
      
      final response = await _apiService.post(
        '/auth/register',
        formData,
        dio.Options(
          contentType: 'multipart/form-data',
          headers: {'Accept': 'application/json'},
        ),
      );
      
      print("Registration response received");
      
      final responseData = _extractResponseData(response);
      if (responseData['status'] == true) {
        print("Registration successful!");
        await _saveUserData(responseData);
      } else {
        print("Registration failed: ${responseData['message']}");
        throw ApiException(responseData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      print("Registration error: $e");
      _handleRequestError(e);
    }
  }
  
  Map<String, dynamic> _extractResponseData(dynamic response) {
    if (response is dio.Response) {
      return response.data;
    } else if (response is Map<String, dynamic>) {
      return response;
    }
    throw ApiException('Invalid response format from server');
  }
  
  // Store the raw API response for future use
  void storeRawApiResponse(Map<String, dynamic> response) {
    try {
      print("Storing raw API response: ${json.encode(response)}");
      
      // Keep track of the entire raw response
      _storage.write('raw_api_response', json.encode(response));
      
      // Extract and store JWT token for debugging
      if (response['token'] != null) {
        final token = response['token'];
        _storage.write('jwt_token', token);
        
        // DEBUG: Decode JWT token to check claims
        try {
          final parts = token.split('.');
          if (parts.length > 1) {
            final payload = parts[1];
            final normalized = base64Url.normalize(payload);
            final decoded = utf8.decode(base64Url.decode(normalized));
            print("DECODED JWT PAYLOAD: $decoded");
            
            // Extract and store role directly from JWT
            final Map<String, dynamic> claims = json.decode(decoded);
            if (claims['role'] != null) {
              final jwtRole = claims['role'].toString();
              print("ROLE FROM JWT: $jwtRole");
              _storage.write('jwt_role', jwtRole);
            }
          }
        } catch (e) {
          print("Error decoding JWT: $e");
        }
      }
      
      // Extract and store user ID if available for future API calls
      if (response['user'] != null && response['user']['_id'] != null) {
        _storage.write('user_id', response['user']['_id'].toString());
      }
    } catch (e) {
      print("Error storing API response: $e");
    }
  }
  
  // Get the raw API response
  Map<String, dynamic>? getRawApiResponse() {
    try {
      final jsonString = _storage.read('raw_api_response');
      if (jsonString != null) {
        return json.decode(jsonString);
      }
    } catch (e) {
      print("Error retrieving raw API response: $e");
    }
    return null;
  }
  
  // Get client code from raw API response
  String? getClientCodeFromRawResponse() {
    try {
      final response = getRawApiResponse();
      if (response != null && response['data'] != null) {
        final userData = response['data'];
        return userData['clientCode'];
      }
    } catch (e) {
      print("Error getting client code from raw response: $e");
    }
    return null;
  }
  
  Future<void> _saveUserData(Map<String, dynamic> data) async {
    // Print all data for debugging
    print("Received data from login/signup: ${json.encode(data)}");
    
    // Save token
    final token = data['token'];
    if (token != null) {
      _apiService.setToken(token);
    }
    
    // Store the complete raw API response
    // IMPORTANT: Save the entire response to be used in other API calls
    storeRawApiResponse(data);
    
    // Save direct reference to user if it exists
    final user = data['user'];
    if (user != null) {
      print("Found direct user data in response: ${json.encode(user)}");
      
      // Directly save this raw user object for future use
      _storage.write('raw_user_data', json.encode(user));
      
      // Extract client code if it exists
      if (user['clientCode'] != null) {
        final clientCode = user['clientCode'].toString();
        print("Found client code in user data: $clientCode");
        _storage.write('client_code', clientCode);
      }
      
      // Extract user ID and role
      if (user['_id'] != null) {
        _storage.write('user_id', user['_id'].toString());
      }
      
      // Save role explicitly - IMPORTANT: This is the fix for the role issue
      if (user['role'] != null) {
        final role = user['role'].toString();
        print("SETTING USER ROLE: $role");
        _storage.write('user_role', role);
      }
      
      // Create UserModel from the user data
      try {
        final userModel = UserModel.fromMap(user);
        currentUser.value = userModel;
        _storage.write(_userKey, userModel.toJson());
        
        // Debug user role
        print("DEBUG SAVE USER: User model created with role: ${userModel.role}");
      } catch (e) {
        print("Error creating UserModel from user data: $e");
      }
      
      return; // Exit early since we've processed the user data
    }
    
    // Traditional user data handling (backward compatibility)
    final userData = data['data'];
    if (userData != null) {
      final userModel = UserModel.fromMap(userData);
      currentUser.value = userModel;
      
      // Debug user role
      print("DEBUG SAVE USER: User role: ${userModel.role}");
      print("DEBUG SAVE USER: User data: ${userModel.toJson()}");
      
      // Get clientCode - either from the user's own clientCode (if they are a client) 
      // or from the clientCode they're assigned to (if they are a user)
      String? clientCode = userModel.clientCode;
      
      // Save clientCode separately for easy access
      if (clientCode != null && clientCode.isNotEmpty) {
        print("DEBUG SAVE USER: Saving client code to local storage: $clientCode");
        _storage.write('client_code', clientCode);
      } else {
        print("DEBUG SAVE USER: No client code found to save");
      }
      
      // Save the user ID separately as well for easy access
      _storage.write('user_id', userModel.id);
      
      // Save user role explicitly
      _storage.write('user_role', userModel.role);
      
      // Save full user data to local storage
      _storage.write(_userKey, userModel.toJson());
      
      Get.snackbar(
        'Success',
        data['message'] ?? 'Registration successful',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );
    }
  }
  
  Future<void> logout() async {
    currentUser.value = null;
    _storage.remove(_userKey);
    _storage.remove('client_code'); // Clear client code
    _storage.remove('user_id');      // Clear user ID
    _storage.remove('raw_api_response'); // Clear raw API response
    
    // Clear API token
    if (_apiService is DioApiService) {
      (_apiService as DioApiService).clearToken();
    }
    
    Get.offAllNamed('/login');
  }
  
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    try {
      // Updated endpoint - use auth endpoint instead of users/profile
      final response = await _apiService.put('auth/profile', data);
      final responseData = _extractResponseData(response);
      
      // Check for successful status
      if (responseData['status'] != true) {
        throw ApiException(responseData['message'] ?? 'Profile update failed');
      }
      
      final userData = responseData['data'];
      if (userData != null) {
        final user = UserModel.fromMap(userData);
        currentUser.value = user;
        _storage.write(_userKey, user.toJson());
        
        // Display success message
        Get.snackbar(
          'Success',
          responseData['message'] ?? 'Profile updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );
        
        return user;
      }
      
      throw ApiException('Invalid response from server');
    } catch (e) {
      print("Profile update error: $e");
      _handleRequestError(e);
      throw ApiException('Failed to update profile');
    }
  }
  
  // Helper methods
  bool get isLoggedIn => currentUser.value != null;
  
  // Fix the isClient and isUser getters to check storage if model is null
  bool get isClient {
    if (currentUser.value != null) {
      return currentUser.value!.role == 'client';
    }
    // Fallback to storage
    final savedRole = _storage.read('user_role');
    return savedRole == 'client';
  }
  
  bool get isUser {
    if (currentUser.value != null) {
      return currentUser.value!.role == 'user';
    }
    // Fallback to storage
    final savedRole = _storage.read('user_role');
    return savedRole == 'user';
  }

  // Helper to get the client code from local storage (for appointment creation)
  String? getClientCode() {
    // Try to get from current user first (in-memory)
    if (currentUser.value?.clientCode != null && currentUser.value!.clientCode!.isNotEmpty) {
      return currentUser.value!.clientCode;
    }
    
    // If not in memory, try from local storage
    return _storage.read('client_code');
  }
  
  // Helper to get the user ID from local storage
  String? getUserId() {
    // Try to get from current user first (in-memory)
    if (currentUser.value?.id != null && currentUser.value!.id.isNotEmpty) {
      return currentUser.value!.id;
    }
    
    // If not in memory, try from local storage
    return _storage.read('user_id');
  }

  void _handleRequestError(dynamic error) {
    if (error is ApiException) {
      // Log the error and rethrow
      print("Api error: ${error.message}");
      throw error;
    } else {
      // Wrap other errors in ApiException
      print("Non-api error: $error");
      throw ApiException(error.toString());
    }
  }

  // Save client code from appointment data
  void saveClientCodeFromAppointment(Map<String, dynamic> appointmentData) {
    try {
      // Check if this appointment data has clientId information
      if (appointmentData['clientId'] != null) {
        String clientCode = "";
        
        // Handle when clientId is a Map
        if (appointmentData['clientId'] is Map) {
          final clientIdMap = appointmentData['clientId'] as Map;
          clientCode = clientIdMap['_id'] ?? clientIdMap['id'] ?? "";
          print("Extracted client code from appointment data: $clientCode");
        } 
        // Handle when clientId is a String
        else if (appointmentData['clientId'] is String) {
          clientCode = appointmentData['clientId'];
          print("Using clientId string from appointment: $clientCode");
        }
        
        // Only save if we found a valid client code
        if (clientCode.isNotEmpty) {
          print("Saving client code to storage: $clientCode");
          _storage.write('client_code', clientCode);
          
          // If the current user doesn't have a client code, update it
          if (currentUser.value != null && 
              (currentUser.value!.clientCode == null || currentUser.value!.clientCode!.isEmpty)) {
            print("Updating current user with client code");
            final updatedUser = currentUser.value!.copyWith(clientCode: clientCode);
            currentUser.value = updatedUser;
            _storage.write(_userKey, updatedUser.toJson());
          }
        }
      }
    } catch (e) {
      print("Error saving client code from appointment: $e");
    }
  }

  // Get raw user data directly from storage
  Map<String, dynamic>? getRawUserData() {
    try {
      final jsonString = _storage.read('raw_user_data');
      if (jsonString != null) {
        return json.decode(jsonString);
      }
    } catch (e) {
      print("Error retrieving raw user data: $e");
    }
    return null;
  }
  
  // Get client code from raw user data (for login/signup response)
  String? getClientCodeFromUserData() {
    try {
      // First check the raw user data
      final userData = getRawUserData();
      if (userData != null && userData['clientCode'] != null) {
        final clientCode = userData['clientCode'].toString();
        print("Found client code in raw user data: $clientCode");
        return clientCode;
      }
      
      // If not found in raw user data, check raw API response
      final response = getRawApiResponse();
      if (response != null) {
        // Check in the 'user' object
        if (response['user'] != null && response['user']['clientCode'] != null) {
          final clientCode = response['user']['clientCode'].toString();
          print("Found client code in raw API response (user): $clientCode");
          return clientCode;
        }
        
        // Check in the 'data' object
        if (response['data'] != null && response['data']['clientCode'] != null) {
          final clientCode = response['data']['clientCode'].toString();
          print("Found client code in raw API response (data): $clientCode");
          return clientCode;
        }
      }
    } catch (e) {
      print("Error getting client code from user data: $e");
    }
    return null;
  }
} 