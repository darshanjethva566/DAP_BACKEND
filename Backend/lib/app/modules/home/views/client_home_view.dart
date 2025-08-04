import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/home_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/modules/appointments/views/client_appointments_view.dart';
import 'package:das_app/app/modules/profile/views/profile_view.dart';
import 'package:das_app/app/modules/analytics/views/analytics_view.dart';
import 'package:das_app/app/routes/app_pages.dart';

class ClientHomeView extends GetView<HomeController> {
  const ClientHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final index = controller.clientSelectedIndex.value;
        switch (index) {
          case 0:
            return const ClientAppointmentsView();
          case 1:
            // If we have an analytics module
            if (Get.isRegistered<AnalyticsView>()) {
              return const AnalyticsView();
            } else {
              // Fallback if analytics module is not implemented yet
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.analytics, size: 64.sp, color: AppColors.textLight),
                    SizedBox(height: 16.h),
                    Text(
                      'Analytics coming soon',
                      style: TextStyle(fontSize: 18.sp, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              );
            }
          case 2:
            return const ProfileView();
          default:
            return const ClientAppointmentsView();
        }
      }),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        currentIndex: controller.clientSelectedIndex.value,
        onTap: controller.changeTab,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
        ),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today, size: 22.sp),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics, size: 22.sp),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store, size: 22.sp),
            label: 'Business',
          ),
        ],
      )),
      // Business controls - toggle availability, set appointments limits, etc.
      floatingActionButton: Obx(() {
        if (controller.clientSelectedIndex.value == 0) {
          // For appointments tab - business settings button
          return FloatingActionButton(
            onPressed: () => Get.toNamed(Routes.SETTINGS),
            backgroundColor: AppColors.accent,
            child: const Icon(Icons.settings, color: Colors.white),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }
} 