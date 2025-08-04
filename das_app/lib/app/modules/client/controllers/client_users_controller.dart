import 'package:get/get.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/repositories/user_repository.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:flutter/material.dart';

class ClientUsersController extends GetxController {
  final UserRepository _repository;
  final AuthService _authService = Get.find<AuthService>();
  
  // Observable lists and loading state
  final users = <UserModel>[].obs;
  final filteredUsers = <UserModel>[].obs;
  final isLoading = false.obs;
  
  // Search controller
  final searchController = TextEditingController();
  final searchQuery = ''.obs;

  ClientUsersController({UserRepository? repository}) 
      : _repository = repository ?? Get.find<UserRepository>();
  
  @override
  void onInit() {
    super.onInit();
    fetchUsers();
    
    // Setup search listener
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      filterUsers();
    });
  }
  
  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
  
  // Fetch all users for the current client
  Future<void> fetchUsers() async {
    if (!_authService.isClient) {
      print('Only clients can access user list');
      return;
    }
    
    isLoading.value = true;
    try {
      final clientUsers = await _repository.getUsersByClient();
      users.value = clientUsers;
      filterUsers(); // Apply initial filtering
      print('Fetched ${users.length} users for client');
    } catch (e) {
      print('Error fetching users: $e');
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }
  
  // Filter users based on search query
  void filterUsers() {
    if (searchQuery.value.isEmpty) {
      filteredUsers.value = users;
    } else {
      final query = searchQuery.value.toLowerCase();
      filteredUsers.value = users.where((user) {
        return user.name.toLowerCase().contains(query) ||
               user.email.toLowerCase().contains(query) ||
               (user.phone != null && user.phone!.contains(query));
      }).toList();
    }
  }
  
  // Error handling
  void _handleError(dynamic error) {
    Get.snackbar(
      'Error',
      error is String ? error : 'Failed to load users',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
    );
  }
} 