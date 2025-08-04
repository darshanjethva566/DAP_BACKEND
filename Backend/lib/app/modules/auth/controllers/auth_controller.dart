import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:das_app/app/data/repositories/auth_repository.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/core/utils/logger.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  
  // Form controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final clientCodeController = TextEditingController();
  final clientBusinessNameController = TextEditingController();
  
  // Loading state
  final isLoading = false.obs;
  
  // Form validation
  final Rx<GlobalKey<FormState>> loginFormKey = GlobalKey<FormState>().obs;
  final Rx<GlobalKey<FormState>> registerFormKey = GlobalKey<FormState>().obs;
  
  // Selected role for registration
  final selectedRole = 'user'.obs;
  final roleOptions = ['user', 'client'];
  
  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    clientCodeController.dispose();
    clientBusinessNameController.dispose();
    super.onClose();
  }
  
  // Login method
  Future<void> login() async {
    if (!loginFormKey.value.currentState!.validate()) return;
    
    try {
      isLoading.value = true;
      
      final user = await _authRepository.login(
        emailController.text,
        passwordController.text,
      );
      
      if (user != null) {
        Get.offAllNamed(Routes.HOME);
      } else {
        Get.snackbar(
          'Error',
          'Invalid email or password',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      LoggerUtil.error('Login error: $e');
      Get.snackbar(
        'Error',
        'An error occurred during login',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Register method
  Future<void> register() async {
    if (!registerFormKey.value.currentState!.validate()) return;
    
    try {
      isLoading.value = true;
      
      final user = await _authRepository.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
        phone: phoneController.text,
        role: selectedRole.value,
        clientCode: selectedRole.value == 'client' ? clientCodeController.text : null,
        clientBusinessName: selectedRole.value == 'client' ? clientBusinessNameController.text : null,
      );
      
      if (user != null) {
        Get.offAllNamed(Routes.HOME);
      } else {
        Get.snackbar(
          'Error',
          'Registration failed. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      LoggerUtil.error('Register error: $e');
      Get.snackbar(
        'Error',
        'An error occurred during registration',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Validation methods
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }
  
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
  
  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    return null;
  }
  
  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (!GetUtils.isPhoneNumber(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }
  
  String? validateClientCode(String? value) {
    if (selectedRole.value == 'client') {
      if (value == null || value.isEmpty) {
        return 'Client code is required';
      }
    }
    return null;
  }
  
  String? validateClientBusinessName(String? value) {
    if (selectedRole.value == 'client') {
      if (value == null || value.isEmpty) {
        return 'Business name is required';
      }
    }
    return null;
  }
} 