import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/appointments_controller.dart';
import 'client_appointments_view.dart';
import 'user_appointments_view.dart';

class AppointmentsView extends GetView<AppointmentsController> {
  const AppointmentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      
      if (controller.currentUser.value == null) {
        return const Center(child: Text('User not found'));
      }
      
      // Show different view based on user role
      return controller.isClient
          ? const ClientAppointmentsView()  // View for service providers (clinics, spas, salons)
          : const UserAppointmentsView();   // View for customers/patients
    });
  }
} 