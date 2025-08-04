import 'package:get/get.dart';
import 'package:das_app/app/modules/appointments/controllers/appointments_controller.dart';

class AppointmentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppointmentsController>(
      () => AppointmentsController(),
      fenix: true,
    );
  }
} 