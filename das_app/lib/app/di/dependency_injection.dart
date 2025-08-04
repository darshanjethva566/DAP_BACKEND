import 'package:get/get.dart';
import 'package:das_app/app/core/utils/dio_api_service.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:das_app/app/data/services/appointment_service.dart';
import 'package:das_app/app/data/repositories/appointments_repository.dart';
import 'package:das_app/app/modules/auth/controllers/auth_controller.dart';
import 'package:das_app/app/modules/home/controllers/home_controller.dart';
import 'package:das_app/app/modules/appointments/controllers/appointments_controller.dart';

class DependencyInjection {
  static void init() {
    // Services
    Get.lazyPut<DioApiService>(
      () => DioApiService(baseUrl: 'http://192.168.248.237:5000/api'),
      fenix: true,
    );
    
    // Register Auth Service
    Get.lazyPut<AuthService>(
      () => AuthService(apiService: Get.find<DioApiService>()),
      fenix: true,
    );
    
    // Register Appointment Service
    Get.lazyPut<AppointmentService>(
      () => AppointmentService(),
      fenix: true,
    );
    
    // Repositories - MUST be before controllers that depend on them
    Get.lazyPut<AppointmentsRepository>(
      () => AppointmentsRepository(),
      fenix: true,
    );
    
    // Controllers - MUST be after their dependencies
    Get.lazyPut<AuthController>(
      () => AuthController(),
      fenix: true,
    );
    
    Get.lazyPut<HomeController>(
      () => HomeController(),
      fenix: true,
    );
    
    Get.lazyPut<AppointmentsController>(
      () => AppointmentsController(repository: Get.find<AppointmentsRepository>()),
      fenix: true,
    );
  }
} 