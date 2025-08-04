import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/home_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/modules/client/views/client_users_view.dart';
import 'package:das_app/app/modules/client/bindings/client_users_binding.dart';
import 'package:das_app/app/modules/appointments/views/client_appointments_view.dart';
import 'package:das_app/app/modules/client/views/client_business_profile_view.dart';
import 'package:das_app/app/modules/profile/views/edit_business_profile_view.dart';

class ClientHomeView extends GetView<HomeController> {
  const ClientHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Register bindings for the client users view
    if (!Get.isRegistered<ClientUsersBinding>()) {
      ClientUsersBinding().dependencies();
    }

    return Obx(() {
      final user = controller.currentUser.value;
      final businessName = user?.clientBusinessName;
      final showAppBar = controller.clientSelectedIndex.value == 0;
      return Scaffold(
        appBar: showAppBar
            ? AppBar(
                title: Text(
                  businessName != null && businessName.isNotEmpty
                      ? businessName
                      : 'Client Home',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                centerTitle: true,
                elevation: 2,
              )
            : null,
        body: Obx(() {
          switch (controller.clientSelectedIndex.value) {
            case 0:
              return const ClientUsersView();
            case 1:
              return const ClientAppointmentsView();
            case 2:
              return const EditBusinessProfileView();
            default:
              return const ClientUsersView();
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
              icon: Icon(Icons.people, size: 22.sp),
              label: 'Users',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today, size: 22.sp),
              label: 'Appointments',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings, size: 22.sp),
              label: 'Settings',
            ),
          ],
        )),
        floatingActionButton: Obx(() {
          if (controller.clientSelectedIndex.value == 0) {
            // For Users tab
            return FloatingActionButton(
              onPressed: () => _showAddUserInfo(),
              backgroundColor: AppColors.accent,
              child: const Icon(Icons.person_add, color: Colors.white),
            );
          } else if (controller.clientSelectedIndex.value == 1) {
            // For Appointments tab
            return FloatingActionButton(
              onPressed: () => Get.to(() => ClientBusinessProfileView()),
              backgroundColor: AppColors.accent,
              child: const Icon(Icons.store, color: Colors.white),
            );
          }
          return const SizedBox.shrink();
        }),
      );
    });
  }

  void _showAddUserInfo() {
    Get.dialog(
      AlertDialog(
        title: const Text('Add New User'),
        content: const Text(
          'To add a new user to your business, share your business code with them. '
              'They can use this code when they register to connect with your business.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
