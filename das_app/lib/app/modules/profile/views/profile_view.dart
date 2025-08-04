import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/profile_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/modules/profile/views/edit_user_profile_view.dart';
import 'package:das_app/app/modules/profile/views/edit_business_profile_view.dart';
import 'dart:io';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to the appropriate edit screen based on user role
              if (controller.userInfo.value['role'] == 'client') {
                Get.to(() => const EditBusinessProfileView());
              } else {
                Get.to(() => const EditUserProfileView());
              }
            },
          ),
        ],
      ),
      body: Obx(() {
        final user = controller.userInfo.value;
        final isClient = user['role'] == 'client';
        
        return SingleChildScrollView(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile header with image
              Center(
                child: Column(
                  children: [
                    _buildProfileImage(user),
                    SizedBox(height: 16.h),
                    Text(
                      user['name'] ?? 'User',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      user['email'] ?? 'email@example.com',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (isClient && user['clientBusinessName'] != null)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          user['clientBusinessName'],
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 32.h),
              
              // Account Information section
              _buildSection('Account Information', [
                _buildListTile('Email', user['email'] ?? '', Icons.email),
                _buildListTile('Phone', user['phone'] ?? '', Icons.phone),
                _buildListTile('Role', _formatRole(user['role']), Icons.badge),
              ]),
              
              SizedBox(height: 16.h),
              
              // Business Information section (only for clients)
              if (isClient) ...[
                _buildSection('Business Information', [
                  _buildListTile('Business Name', user['clientBusinessName'] ?? '', Icons.business),
                  _buildListTile(
                    'Appointment Duration', 
                    '${user['appointmentDuration'] ?? '30'} minutes', 
                    Icons.timer
                  ),
                  _buildListTile(
                    'Theme Color', 
                    user['themeColor'] ?? '#3366FF', 
                    Icons.color_lens,
                    trailing: Container(
                      width: 24.w,
                      height: 24.h,
                      decoration: BoxDecoration(
                        color: _hexToColor(user['themeColor'] ?? '#3366FF'),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                ]),
                SizedBox(height: 16.h),
              ],
              
              // Preferences section
              _buildSection('Preferences', [
                _buildListTile('Notifications', 'On', Icons.notifications),
                _buildListTile('Language', 'English', Icons.language),
              ]),
              
              SizedBox(height: 16.h),
              
              // Other section
              _buildSection('Other', [
                _buildListTile('Help & Support', '', Icons.help),
                _buildListTile('About', '', Icons.info),
              ]),
              
              SizedBox(height: 24.h),
              
              // Logout button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                  onPressed: controller.logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
  
  Widget _buildProfileImage(Map<String, dynamic> user) {
    final logoUrl = user['logoUrl'];
    final isClient = user['role'] == 'client';
    
    // If user has a logo URL (for clients) or profile image
    if (logoUrl != null && logoUrl.isNotEmpty) {
      // Check if it's a network URL or a local file path
      if (logoUrl.startsWith('http')) {
        return CircleAvatar(
          radius: 50.r,
          backgroundImage: NetworkImage(logoUrl),
        );
      } else {
        // Try to load from local file path if it exists
        try {
          final file = File(logoUrl);
          if (file.existsSync()) {
            return CircleAvatar(
              radius: 50.r,
              backgroundImage: FileImage(file),
            );
          }
        } catch (e) {
          // Fallback to default avatar if file doesn't exist
        }
      }
    }
    
    // Default avatar with first letter of name or icon
    return CircleAvatar(
      radius: 50.r,
      backgroundColor: AppColors.primary.withOpacity(0.1),
      child: isClient
          ? Icon(
              Icons.business,
              size: 50.r,
              color: AppColors.primary,
            )
          : Text(
              user['name']?.substring(0, 1).toUpperCase() ?? 'U',
              style: TextStyle(
                fontSize: 32.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
    );
  }
  
  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
  
  Widget _buildListTile(String title, String subtitle, IconData icon, {Widget? trailing}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: () {
        if (trailing == null) {
          Get.snackbar(title, 'This feature is coming soon');
        }
      },
    );
  }
  
  String _formatRole(String? role) {
    if (role == null) return 'User';
    return role.substring(0, 1).toUpperCase() + role.substring(1);
  }
  
  Color _hexToColor(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }
} 