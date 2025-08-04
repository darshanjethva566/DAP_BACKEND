import 'package:get/get.dart';
import 'package:das_app/app/data/repositories/auth_repository.dart';
import 'package:das_app/app/data/repositories/appointment_repository.dart';
import 'package:das_app/app/data/repositories/prescription_repository.dart';

class DependencyInjection {
  static void init() {
    // Repositories
    Get.lazyPut<AuthRepository>(() => AuthRepository(), fenix: true);
    Get.lazyPut<AppointmentRepository>(() => AppointmentRepository(), fenix: true);
    Get.lazyPut<PrescriptionRepository>(() => PrescriptionRepository(), fenix: true);
  }
} 