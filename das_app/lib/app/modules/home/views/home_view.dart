import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/home_controller.dart';
import 'client_home_view.dart';
import 'user_home_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.authService.currentUser.value == null) {
        // Show loading indicator if user is not loaded yet
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // Debug prints to help diagnose the issue
      print("HOME VIEW: Current user role: ${controller.authService.currentUser.value?.role}");
      print("HOME VIEW: Is client? ${controller.authService.isClient}");
      print("HOME VIEW: Is user? ${controller.authService.isUser}");

      // Get the role from storage as fallback
      final savedRole = Get.find<GetStorage>().read('user_role') ?? 'unknown';
      print("HOME VIEW: Role from storage: $savedRole");

      // Check the role and return the appropriate view
      if (controller.authService.isClient) {
        print("HOME VIEW: Showing ClientHomeView");
        return ClientHomeView();
      } else if (controller.authService.isUser) {
        print("HOME VIEW: Showing UserHomeView");
        return UserHomeView();
      } else {
        // Show error if role is not recognized
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Unknown user role: ${controller.authService.currentUser.value?.role ?? 'null'}"),
                Text("Role from storage: $savedRole"),
                ElevatedButton(
                  onPressed: () => controller.authService.logout(),
                  child: const Text("Logout and try again"),
                ),
              ],
            ),
          ),
        );
      }
    });
  }
} 