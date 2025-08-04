import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/home_controller.dart';
import 'client_home_view.dart';
import 'user_home_view.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/modules/appointments/views/appointments_view.dart';
import 'package:das_app/app/modules/profile/views/profile_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.currentUser.value == null) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      
      // Show different view based on user role
      return controller.isClient
          ? const ClientHomeView()  // View for businesses (clinics, spas, salons)
          : const UserHomeView();   // View for customers/patients
    });
  }
} 