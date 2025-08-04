import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/home_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/modules/appointments/views/user_appointments_view.dart';
import 'package:das_app/app/modules/profile/views/profile_view.dart';
import 'package:das_app/app/modules/providers/views/providers_view.dart';
import 'package:das_app/app/routes/app_pages.dart';

class UserHomeView extends GetView<HomeController> {
  const UserHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final index = controller.userSelectedIndex.value;
        switch (index) {
          case 0:
            return const UserAppointmentsView();
          case 1:
            // Providers/Browse view
            if (Get.isRegistered<ProvidersView>()) {
              return const ProvidersView();
            } else {
              // Fallback if providers module isn't implemented yet
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.store, size: 64.sp, color: AppColors.textLight),
                    SizedBox(height: 16.h),
                    Text(
                      'Explore providers coming soon',
                      style: TextStyle(fontSize: 18.sp, color: AppColors.textSecondary),
                    ),
                    SizedBox(height: 24.h),
                    ElevatedButton.icon(
                      onPressed: () => Get.toNamed(Routes.CREATE_APPOINTMENT),
                      icon: const Icon(Icons.add),
                      label: const Text('Book an Appointment'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                      ),
                    ),
                  ],
                ),
              );
            }
          case 2:
            return const ProfileView();
          default:
            return const UserAppointmentsView();
        }
      }),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        currentIndex: controller.userSelectedIndex.value,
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
            label: 'My Appointments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store, size: 22.sp),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 22.sp),
            label: 'Profile',
          ),
        ],
      )),
      // Add button for booking new appointments
      floatingActionButton: Obx(() {
        if (controller.userSelectedIndex.value == 0) {
          return FloatingActionButton(
            onPressed: () => Get.toNamed(Routes.CREATE_APPOINTMENT),
            backgroundColor: AppColors.accent,
            child: const Icon(Icons.add, color: Colors.white),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }
} 