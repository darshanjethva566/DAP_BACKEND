import 'package:das_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/profile_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/modules/profile/views/edit_user_profile_view.dart';

class UserProfileView extends GetView<ProfileController> {
  const UserProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to the edit user profile view
              Get.to(() => const EditUserProfileView());
            },
          ),
          IconButton(
            onPressed: controller.logout, 
            icon: const Icon(Icons.logout)
          ),
        ],
      ),
      body: Obx(() {
        final user = controller.userInfo.value;
        
        return ListView(
          padding: EdgeInsets.all(24.r),
          children: [
            // User avatar
            Center(
              child: CircleAvatar(
                radius: 50.r,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  user['name']?.substring(0, 1).toUpperCase() ?? 'U',
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Center(
              child: Text(
                user['name'] ?? 'User',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Center(
              child: Text(
                user['email'] ?? 'email@example.com',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(height: 32.h),
            
            // Profile details
            ListTile(
              leading: Icon(Icons.person, color: AppColors.primary),
              title: const Text('Name'),
              subtitle: Text(user['name'] ?? ''),
            ),
            ListTile(
              leading: Icon(Icons.email, color: AppColors.primary),
              title: const Text('Email'),
              subtitle: Text(user['email'] ?? ''),
            ),
            ListTile(
              leading: Icon(Icons.phone, color: AppColors.primary),
              title: const Text('Phone'),
              subtitle: Text(user['phone'] ?? ''),
            ),
            if (user['clientCode'] != null)
              ListTile(
                leading: Icon(Icons.business, color: AppColors.primary),
                title: const Text('Business Code'),
                subtitle: Text(user['clientCode'] ?? ''),
                enabled: false,
              ),
            if (user['address'] != null && user['address'].toString().isNotEmpty)
              ListTile(
                leading: Icon(Icons.location_on, color: AppColors.primary),
                title: const Text('Address'),
                subtitle: Text(user['address'] ?? ''),
              ),
          ],
        );
      }),
    );
  }
} 