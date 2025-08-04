import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:das_app/app/data/models/profile_model.dart';
import 'package:das_app/app/core/utils/picker_utils.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

class ProfileController extends GetxController {
  // Dependencies
  final AuthService _authService = Get.find<AuthService>();
  final GetStorage _storage = GetStorage();
  
  // Loading state
  final isLoading = false.obs;
  
  // User info (simplified for now)
  final Rx<Map<String, dynamic>> userInfo = Rx<Map<String, dynamic>>({
    'name': 'Test User',
    'email': 'test@example.com',
    'phone': '+1 234 567 8901',
    'profileImage': null,
  });
  
  // Dynamic profile templates
  final Rx<UserProfileTemplate> userTemplate = Rx<UserProfileTemplate>(UserProfileTemplate.defaultUserTemplate());
  final Rx<BusinessProfileTemplate> businessTemplate = Rx<BusinessProfileTemplate>(BusinessProfileTemplate.defaultBusinessTemplate());
  
  // Selected image for profile or business logo
  final Rx<File?> selectedImage = Rx<File?>(null);
  
  // Form controllers for dynamic fields
  final Map<String, TextEditingController> textControllers = {};
  
  @override
  void onInit() {
    super.onInit();
    loadUserInfo();
    setupTemplates();
  }
  
  @override
  void onClose() {
    // Dispose all text controllers
    textControllers.forEach((_, controller) => controller.dispose());
    super.onClose();
  }
  
  // Load user info from local storage or service
  void loadUserInfo() {
    if (_authService.currentUser.value != null) {
      final user = _authService.currentUser.value!;
      
      // Build user info map from user model
      userInfo.value = {
        'name': user.name,
        'email': user.email,
        'phone': user.phone ?? '',
        'role': user.role,
      };
      
      // Add additional fields for clients
      if (user.role == 'client') {
        userInfo.value.addAll({
          'clientBusinessName': user.clientBusinessName ?? '',
          'logoUrl': user.logoUrl ?? '',
          'themeColor': user.themeColor ?? '#3366FF',
          'appointmentDuration': user.appointmentDuration?.toString() ?? '30',
          'appointmentLimit': user.appointmentLimit?.toString() ?? '10',
          'businessStartTime': user.businessStartTime ?? '',
        });
      }
    }
  }
  
  // Set up dynamic profile templates and initialize controllers
  void setupTemplates() {
    // Initialize controllers for user template
    for (var field in userTemplate.value.fields) {
      final controller = TextEditingController(text: getFieldValueFromUserInfo(field.id));
      textControllers[field.id] = controller;
    }
    
    // Initialize controllers for business template
    for (var field in businessTemplate.value.fields) {
      final controller = TextEditingController(text: getFieldValueFromUserInfo(field.id));
      textControllers[field.id] = controller;
    }
  }
  
  // Get field value from user info based on field ID
  String getFieldValueFromUserInfo(String fieldId) {
    switch (fieldId) {
      case 'name':
        return userInfo.value['name'] ?? '';
      case 'email':
        return userInfo.value['email'] ?? '';
      case 'phone':
        return userInfo.value['phone'] ?? '';
      case 'businessName':
        return userInfo.value['clientBusinessName'] ?? '';
      case 'appointmentDuration':
        return userInfo.value['appointmentDuration'] ?? '30';
      case 'themeColor':
        return userInfo.value['themeColor'] ?? '#3366FF';
      case 'appointmentLimit':
        return userInfo.value['appointmentLimit'] ?? '10';
      case 'businessStartTime':
        return userInfo.value['businessStartTime'] ?? '';
      default:
        return userInfo.value[fieldId] ?? '';
    }
  }
  
  // Image picker function
  Future<void> pickImage(BuildContext context) async {
    try {
      final File? pickedImage = await PickerUtils.showImageSourceDialog(context);
      
      if (pickedImage != null) {
        selectedImage.value = pickedImage;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    }
  }
  
  // Color picker function
  Future<void> pickColor(BuildContext context, String fieldId) async {
    final controller = textControllers[fieldId];
    if (controller == null) return;
    
    // Extract current color or use default
    Color currentColor = Colors.blue;
    try {
      if (controller.text.startsWith('#')) {
        currentColor = PickerUtils.hexToColor(controller.text);
      }
    } catch (e) {
      print('Error parsing color: $e');
    }
    
    final Color? pickedColor = await PickerUtils.showColorPickerDialog(
      context,
      initialColor: currentColor,
    );
    
    if (pickedColor != null) {
      controller.text = PickerUtils.colorToHex(pickedColor);
    }
  }
  
  // Time picker function
  Future<void> pickTime(BuildContext context, String fieldId) async {
    final controller = textControllers[fieldId];
    if (controller == null) return;
    
    // Parse current time or use default
    TimeOfDay initialTime = TimeOfDay.now();
    try {
      if (controller.text.isNotEmpty) {
        final parts = controller.text.split(':');
        if (parts.length == 2) {
          initialTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      }
    } catch (e) {
      print('Error parsing time: $e');
    }
    
    final TimeOfDay? pickedTime = await PickerUtils.showTimePickerDialog(
      context,
      initialTime: initialTime,
    );
    
    if (pickedTime != null) {
      // Format as HH:MM
      controller.text = '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
    }
  }
  
  // Date picker function
  Future<void> pickDate(BuildContext context, String fieldId) async {
    final controller = textControllers[fieldId];
    if (controller == null) return;
    
    // Parse current date or use today
    DateTime initialDate = DateTime.now();
    try {
      if (controller.text.isNotEmpty) {
        initialDate = DateFormat('yyyy-MM-dd').parse(controller.text);
      }
    } catch (e) {
      print('Error parsing date: $e');
    }
    
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    
    if (pickedDate != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(pickedDate);
    }
  }
  
  // Update user profile with dynamic fields
  Future<void> updateUserProfile() async {
    isLoading.value = true;
    
    try {
      // Collect field values from controllers
      Map<String, dynamic> profileData = {};
      
      for (var field in userTemplate.value.fields) {
        final controller = textControllers[field.id];
        if (controller != null && controller.text.isNotEmpty) {
          profileData[field.id] = controller.text;
        }
      }
      
      // Add profile image if selected
      if (selectedImage.value != null) {
        profileData['profileImage'] = selectedImage.value!.path;
      }
      
      // Call the auth service to update profile
      await _authService.updateProfile(profileData);
      
      // Update local user info
      userInfo.value = {...userInfo.value, ...profileData};
      
      Get.back(); // Return to profile screen
      
      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Update business profile with dynamic fields
  Future<void> updateBusinessProfile() async {
    isLoading.value = true;
    
    try {
      // Collect field values from controllers
      Map<String, dynamic> profileData = {};
      
      for (var field in businessTemplate.value.fields) {
        final controller = textControllers[field.id];
        if (controller != null && controller.text.isNotEmpty) {
          
          // Special handling for specific fields to match backend expectations
          if (field.id == 'businessName') {
            profileData['clientBusinessName'] = controller.text;
          } else if (field.id == 'appointmentDuration') {
            profileData['appointmentDuration'] = int.tryParse(controller.text) ?? 30;
          } else if (field.id == 'appointmentLimit') {
            profileData['appointmentLimit'] = int.tryParse(controller.text) ?? 10;
          } else if (field.id == 'businessStartTime') {
            profileData['businessStartTime'] = controller.text;
          } else {
            profileData[field.id] = controller.text;
          }
        }
      }
      
      // Add logo image if selected
      if (selectedImage.value != null) {
        profileData['logoUrl'] = selectedImage.value!.path;
      }
      
      // Call the auth service to update profile
      await _authService.updateProfile(profileData);
      
      // Update local user info
      userInfo.value = {...userInfo.value, ...profileData};
      
      Get.back(); // Return to profile screen
      
      Get.snackbar(
        'Success',
        'Business profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update business profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Logout function
  void logout() async {
    await _authService.logout();
  }
} 