import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/profile_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/routes/app_pages.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Get.toNamed(Routes.SETTINGS),
          ),
        ],
      ),
      body: Obx(() {
        final user = controller.currentUser.value;
        
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }
        
        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile header
              _buildProfileHeader(user),
              SizedBox(height: 24.h),
              
              // Different sections based on user role
              controller.isClient
                  ? _buildClientProfile(user)
                  : _buildUserProfile(user),
              
              SizedBox(height: 24.h),
              
              // Logout button
              ElevatedButton.icon(
                onPressed: controller.logout,
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 50.h),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
  
  Widget _buildProfileHeader(dynamic user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 40.r,
          backgroundColor: AppColors.primaryLight,
          backgroundImage: user.logoUrl != null
              ? NetworkImage('${user.logoUrl}')
              : null,
          child: user.logoUrl == null
              ? Text(
                  user.name?.substring(0, 1).toUpperCase() ?? 'U',
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                )
              : null,
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name ?? 'User',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                controller.isClient ? 'Business Account' : 'User Account',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                user.email ?? 'No email',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildClientProfile(dynamic user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Business Information'),
        Card(
          margin: EdgeInsets.only(top: 8.h),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.business,
                  title: 'Business Name',
                  value: user.clientBusinessName ?? 'Not set',
                ),
                SizedBox(height: 16.h),
                _buildInfoRow(
                  icon: Icons.code,
                  title: 'Client Code',
                  value: user.clientCode ?? 'Not set',
                ),
                SizedBox(height: 16.h),
                _buildInfoRow(
                  icon: Icons.phone,
                  title: 'Phone',
                  value: user.phone ?? 'Not set',
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16.h),
        
        _buildSectionTitle('Business Settings'),
        Card(
          margin: EdgeInsets.only(top: 8.h),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.access_time,
                  title: 'Start Time',
                  value: user.clinicStartTime ?? 'Not set',
                ),
                SizedBox(height: 16.h),
                _buildInfoRow(
                  icon: Icons.timelapse,
                  title: 'Appointment Duration',
                  value: user.appointmentDuration != null
                      ? '${user.appointmentDuration} minutes'
                      : 'Not set',
                ),
                SizedBox(height: 16.h),
                _buildInfoRow(
                  icon: Icons.format_list_numbered,
                  title: 'Appointment Limit',
                  value: user.appointmentLimit != null
                      ? '${user.appointmentLimit} per day'
                      : 'Not set',
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 24.h),
        
        ElevatedButton.icon(
          onPressed: () => Get.toNamed(Routes.SETTINGS),
          icon: const Icon(Icons.edit),
          label: const Text('Edit Business Profile'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: Size(double.infinity, 50.h),
          ),
        ),
      ],
    );
  }
  
  Widget _buildUserProfile(dynamic user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Personal Information'),
        Card(
          margin: EdgeInsets.only(top: 8.h),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.person,
                  title: 'Name',
                  value: user.name ?? 'Not set',
                ),
                SizedBox(height: 16.h),
                _buildInfoRow(
                  icon: Icons.phone,
                  title: 'Phone',
                  value: user.phone ?? 'Not set',
                ),
                SizedBox(height: 16.h),
                _buildInfoRow(
                  icon: Icons.email,
                  title: 'Email',
                  value: user.email ?? 'Not set',
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 24.h),
        
        ElevatedButton.icon(
          onPressed: () => Get.toNamed(Routes.SETTINGS),
          icon: const Icon(Icons.edit),
          label: const Text('Edit Profile'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: Size(double.infinity, 50.h),
          ),
        ),
      ],
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
  
  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            size: 20.sp,
            color: AppColors.primary,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
} 