import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:das_app/app/core/utils/api_exception.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/core/utils/picker_utils.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  final isLoading = false.obs;
  final selectedRole = Rx<String>('user');
  
  // Common form controllers for registration
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController phoneController;
  
  // User-specific form controllers
  late TextEditingController clientCodeController;
  
  // Client-specific form controllers
  late TextEditingController businessNameController;
  late TextEditingController businessStartTimeController;
  late TextEditingController appointmentDurationController;
  late TextEditingController businessTypeController;
  late TextEditingController businessAddressController;
  late TextEditingController logoUrlController;
  late TextEditingController themeColorController;
  late TextEditingController appointmentLimitController;
  
  // Observable fields for pickers
  final selectedColor = Rx<Color>(Colors.blue);
  final selectedTime = Rx<TimeOfDay?>(null);
  final selectedLogo = Rx<File?>(null);
  
  @override
  void onInit() {
    super.onInit();
    // Initialize common controllers
    nameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    phoneController = TextEditingController();
    
    // Initialize user-specific controllers
    clientCodeController = TextEditingController();
    
    // Initialize client-specific controllers
    businessNameController = TextEditingController();
    businessStartTimeController = TextEditingController(text: '9:00 AM');
    appointmentDurationController = TextEditingController(text: '30');
    businessTypeController = TextEditingController();
    businessAddressController = TextEditingController();
    logoUrlController = TextEditingController();
    themeColorController = TextEditingController(text: '#3366FF');
    appointmentLimitController = TextEditingController(text: '10');
    
    // Initialize default values for observables
    selectedColor.value = Colors.blue;
    selectedTime.value = const TimeOfDay(hour: 9, minute: 0);
  }
  
  @override
  void onClose() {
    // Dispose common controllers
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    
    // Dispose user-specific controllers
    clientCodeController.dispose();
    
    // Dispose client-specific controllers
    businessNameController.dispose();
    businessStartTimeController.dispose();
    appointmentDurationController.dispose();
    businessTypeController.dispose();
    businessAddressController.dispose();
    logoUrlController.dispose();
    themeColorController.dispose();
    appointmentLimitController.dispose();
    super.onClose();
  }
  
  void setRole(String role) {
    selectedRole.value = role;
  }
  
  // Image picker function
  Future<void> pickLogo(BuildContext context) async {
    try {
      print("Opening image picker dialog...");
      final File? pickedImage = await PickerUtils.showImageSourceDialog(context);
      
      if (pickedImage != null) {
        // Double check if file exists and is accessible
        try {
          final fileExists = await pickedImage.exists();
          final fileSize = await pickedImage.length();
          
          print("Image selection result: ${pickedImage.path}");
          print("File exists: $fileExists, size: $fileSize bytes");
          
          if (fileExists && fileSize > 0) {
            // Update with the selected image
            selectedLogo.value = pickedImage;
            
            // Set the full path to the image
            logoUrlController.text = pickedImage.path;
            
            // Force UI update
            selectedLogo.refresh();
            
            Get.snackbar(
              'Image Selected',
              'Logo image selected successfully',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green.shade100,
              duration: const Duration(seconds: 2),
            );
          } else {
            print("Selected image file is invalid: exists=$fileExists, size=$fileSize");
            selectedLogo.value = null;
            logoUrlController.text = '';
            Get.snackbar(
              'Error',
              'Selected image file is invalid or empty',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.shade100,
            );
          }
        } catch (fileError) {
          print("Error verifying file: $fileError");
          selectedLogo.value = null;
          logoUrlController.text = '';
          Get.snackbar(
            'Error',
            'Error accessing selected image: ${fileError.toString()}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade100,
          );
        }
      } else {
        print("No image was selected by user");
        // We don't clear existing selection if user cancels
      }
    } catch (e) {
      print("Error in pickLogo: $e");
      Get.snackbar(
        'Error',
        'Failed to pick image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    }
  }
  
  // Color picker function
  Future<void> pickColor(BuildContext context) async {
    final Color? pickedColor = await PickerUtils.showColorPickerDialog(
      context,
      initialColor: selectedColor.value,
    );
    if (pickedColor != null) {
      selectedColor.value = pickedColor;
      themeColorController.text = PickerUtils.colorToHex(pickedColor);
    }
  }
  
  // Time picker function
  Future<void> pickTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await PickerUtils.showTimePickerDialog(
      context,
      initialTime: selectedTime.value ?? TimeOfDay.now(),
    );
    if (pickedTime != null) {
      selectedTime.value = pickedTime;
      businessStartTimeController.text = PickerUtils.formatTimeOfDay(pickedTime);
    }
  }
  
  Future<void> login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Error', 
        'Please enter both email and password',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    isLoading.value = true;
    try {
      print("DEBUG LOGIN: Logging in with ${emailController.text}");
      await _authService.login(
        emailController.text.trim(),
        passwordController.text,
      );
      
      // Debug the user after login
      print("DEBUG LOGIN: Login successful");
      print("DEBUG LOGIN: User role: ${_authService.currentUser.value?.role}");
      print("DEBUG LOGIN: Is client? ${_authService.currentUser.value?.role == 'client'}");
      
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      print("DEBUG LOGIN: Login failed - $e");
      final errorMessage = e is ApiException
          ? e.message
          : 'An unexpected error occurred. Please try again.';
          
      Get.snackbar(
        'Login Failed',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> register() async {
    if (!_validateRegistrationForm()) return;
    
    isLoading.value = true;
    try {
      if (selectedRole.value == 'client') {
        await _registerAsClient();
      } else {
        await _registerAsUser();
      }
      
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      final errorMessage = e is ApiException
          ? e.message
          : 'An unexpected error occurred. Please try again.';
          
      Get.snackbar(
        'Registration Failed',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> _registerAsUser() async {
    // Validate user-specific fields
    if (clientCodeController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter the business client code to register under',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    // Client code should not be too short
    if (clientCodeController.text.trim().length < 3) {
      Get.snackbar(
        'Error',
        'Client code must be at least 3 characters long',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    try {
      await _authService.registerUser(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: phoneController.text.isEmpty ? null : phoneController.text.trim(),
        clientCode: clientCodeController.text.trim(),
      );
    } catch (e) {
      print("Registration error: $e");
      // Handle specific errors with better messages
      if (e.toString().contains('client code') && 
          e.toString().toLowerCase().contains('not found')) {
        Get.snackbar(
          'Registration Failed',
          'The business client code you entered was not found. Please check with the business owner.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
        return;
      }
      rethrow;
    }
  }
  
  Future<void> _registerAsClient() async {
    // Validate client-specific fields
    if (businessNameController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your business name',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    // Get client code if provided, otherwise it will be auto-generated
    String? clientCode;
    
    // If client code is provided, validate it first
    if (clientCodeController.text.isNotEmpty) {
      clientCode = clientCodeController.text.trim();
      // Client code should not be too short
      if (clientCode.length < 3) {
        Get.snackbar(
          'Error',
          'Client code must be at least 3 characters long',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }
    
    // Convert duration string to int
    int? appointmentDuration;
    try {
      appointmentDuration = int.parse(appointmentDurationController.text.trim());
    } catch (e) {
      appointmentDuration = 30; // Default value
    }
    
    // Convert appointment limit string to int
    int? appointmentLimit;
    try {
      appointmentLimit = int.parse(appointmentLimitController.text.trim());
    } catch (e) {
      appointmentLimit = 10; // Default value
    }
    
    // For image handling - use logoUrlController's text which contains the file path
    String? logoUrl = null;
    
    // Check if we have a valid logo selected
    if (selectedLogo.value != null && logoUrlController.text.isNotEmpty) {
      final logoFile = selectedLogo.value!;
      
      // Verify the file exists and is accessible
      if (await logoFile.exists()) {
        logoUrl = logoFile.path;
        print("Using logo path: $logoUrl");
        print("Selected logo exists: ${await logoFile.exists()}");
        print("Selected logo size: ${await logoFile.length()} bytes");
      } else {
        print("Logo file no longer exists at path: ${logoFile.path}");
        logoUrl = null;
      }
    } else {
      print("No logo selected, server will use default logo");
    }
    
    try {
      await _authService.registerClient(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: phoneController.text.isEmpty ? null : phoneController.text.trim(),
        clientCode: clientCode,
        businessDetails: {
          'businessName': businessNameController.text.trim(),
          'businessStartTime': businessStartTimeController.text.trim(),
          'appointmentDuration': appointmentDuration,
          'businessType': businessTypeController.text.trim(),
          'businessAddress': businessAddressController.text.trim(),
          'logoUrl': logoUrl,
          'themeColor': themeColorController.text.trim(),
          'appointmentLimit': appointmentLimit,
        },
      );
    } catch (e) {
      print("Registration error: $e");
      // Handle specific errors with better messages
      if (e.toString().contains('duplicate key error') && 
          e.toString().contains('clientCode')) {
        Get.snackbar(
          'Registration Failed',
          'Client code is already in use. Please try a different code.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
        return;
      }
      rethrow;
    }
  }
  
  bool _validateRegistrationForm() {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in all required fields',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    
    // Basic email validation
    if (!GetUtils.isEmail(emailController.text.trim())) {
      Get.snackbar(
        'Error',
        'Please enter a valid email address',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    
    // Basic password validation (minimum length)
    if (passwordController.text.length < 6) {
      Get.snackbar(
        'Error',
        'Password must be at least 6 characters long',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    
    return true;
  }
} 