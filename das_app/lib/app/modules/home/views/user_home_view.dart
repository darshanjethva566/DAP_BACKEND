import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../profile/views/user_profile_view.dart';
import '../controllers/home_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/modules/appointments/views/user_appointments_view.dart';

class UserHomeView extends GetView<HomeController> {
  const UserHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final user = controller.currentUser.value;
        final businessName = user?.clientBusinessName;
        final logoUrl = user?.logoUrl;
        return Column(
          children: [
            if (businessName != null && businessName.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 40.h, bottom: 16.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (logoUrl != null && logoUrl.isNotEmpty)
                      CircleAvatar(
                        backgroundImage: NetworkImage(logoUrl),
                        radius: 28.r,
                        backgroundColor: Colors.transparent,
                      ),
                    if (logoUrl != null && logoUrl.isNotEmpty)
                      SizedBox(width: 12.w),
                    Text(
                      businessName,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: Obx(() {
                switch (controller.userSelectedIndex.value) {
                  case 0:
                    return UserAppointmentsView();
                  case 1:
                    return UserProfileView();
                  default:
                    return UserAppointmentsView();
                }
              }),
            ),
          ],
        );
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
            icon: Icon(Icons.person, size: 22.sp),
            label: 'Profile',
          ),
        ],
      )),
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
