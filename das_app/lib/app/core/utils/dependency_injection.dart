import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:das_app/app/modules/home/controllers/home_controller.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:das_app/app/core/utils/dio_api_service.dart';
import 'package:das_app/app/modules/auth/controllers/auth_controller.dart';
import 'package:das_app/app/modules/appointments/controllers/appointments_controller.dart';
import 'package:das_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:das_app/app/data/services/appointment_service.dart';
import 'package:das_app/app/data/repositories/appointments_repository.dart';
import 'package:das_app/app/core/utils/api_service.dart';

class DependencyInjection {
  DependencyInjection._();
  
  static Future<void> init() async {
    // Initialize GetStorage
    await GetStorage.init();
    
    // Set the appropriate base URL based on the environment
    final baseUrl = kDebugMode 
        ? 'http://192.168.248.237:5000/api/' // Local development server 
        : 'https://api.das-appointments.com/api/v1'; // Production server
    
    // Register API Service
    final apiService = DioApiService(
      baseUrl: baseUrl,
    );
    Get.put<ApiService>(apiService, permanent: true);
    
    // Register Auth Service
    Get.put<AuthService>(
      AuthService(apiService: apiService),
      permanent: true,
    );
    
    // Register Appointment Service
    Get.lazyPut<AppointmentService>(
      () => AppointmentService(),
      fenix: true,
    );
    
    // Register repositories
    Get.lazyPut<AppointmentsRepository>(
      () => AppointmentsRepository(),
      fenix: true,
    );
    
    // Register controllers
    Get.lazyPut<AuthController>(
      () => AuthController(),
      fenix: true,
    );
    
    Get.lazyPut<HomeController>(
      () => HomeController(),
      fenix: true,
    );
    
    Get.lazyPut<ProfileController>(
      () => ProfileController(),
      fenix: true,
    );
    
    Get.lazyPut<AppointmentsController>(
      () => AppointmentsController(repository: Get.find<AppointmentsRepository>()),
      fenix: true,
    );
  }
} 