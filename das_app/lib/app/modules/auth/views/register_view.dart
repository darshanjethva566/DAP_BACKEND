import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;
import '../controllers/auth_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/core/utils/picker_utils.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Sign up to get started',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 24.h),
                
                // Role selection
                Text(
                  'I want to register as:',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 12.h),
                Obx(() => Row(
                  children: [
                    Expanded(
                      child: _buildRoleCard(
                        title: 'User',
                        icon: Icons.person,
                        description: 'Book appointments with businesses',
                        isSelected: controller.selectedRole.value == 'user',
                        onTap: () => controller.setRole('user'),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: _buildRoleCard(
                        title: 'Business',
                        icon: Icons.store,
                        description: 'Offer services and manage appointments',
                        isSelected: controller.selectedRole.value == 'client',
                        onTap: () => controller.setRole('client'),
                      ),
                    ),
                  ],
                )),
                
                SizedBox(height: 24.h),
                
                // Common info form
                Text(
                  'Basic Information',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: controller.nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: controller.emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: controller.passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password *',
                    prefixIcon: Icon(Icons.lock_outline),
                    helperText: 'Must be at least 6 characters',
                  ),
                  obscureText: true,
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: controller.phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                
                // User-specific fields
                Obx(() {
                  if (controller.selectedRole.value == 'user') {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 24.h),
                        Text(
                          'Connect to a Business',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        TextFormField(
                          controller: controller.clientCodeController,
                          decoration: InputDecoration(
                            labelText: 'Business Client Code',
                            hintText: 'Enter the business code to connect with',
                            helperText: 'Ask the business owner for their client code',
                            helperMaxLines: 2,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            prefixIcon: const Icon(Icons.business),
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                      ],
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                }),
                
                // Client-specific fields
                Obx(() {
                  if (controller.selectedRole.value == 'client') {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 24.h),
                        Text(
                          'Business Details',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        TextField(
                          controller: controller.businessNameController,
                          decoration: const InputDecoration(
                            labelText: 'Business Name *',
                            prefixIcon: Icon(Icons.business),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        TextField(
                          controller: controller.businessTypeController,
                          decoration: const InputDecoration(
                            labelText: 'Business Type/Category',
                            prefixIcon: Icon(Icons.category),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        TextField(
                          controller: controller.businessAddressController,
                          decoration: const InputDecoration(
                            labelText: 'Business Address',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          maxLines: 2,
                        ),
                        SizedBox(height: 16.h),
                        
                        // Time Picker Field
                        TextField(
                          controller: controller.businessStartTimeController,
                          readOnly: true,
                          onTap: () => controller.pickTime(context),
                          decoration: const InputDecoration(
                            labelText: 'Business Start Time *',
                            hintText: 'e.g. 9:00 AM',
                            prefixIcon: Icon(Icons.access_time),
                            suffixIcon: Icon(Icons.arrow_drop_down),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        
                        TextField(
                          controller: controller.appointmentDurationController,
                          decoration: const InputDecoration(
                            labelText: 'Appointment Duration (minutes) *',
                            hintText: 'e.g. 30',
                            prefixIcon: Icon(Icons.timer),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 16.h),
                        
                        TextField(
                          controller: controller.appointmentLimitController,
                          decoration: const InputDecoration(
                            labelText: 'Max Appointments Per Day',
                            hintText: 'e.g. 10',
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 16.h),
                        
                        // Logo Picker
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Business Logo',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Obx(() => GestureDetector(
                              onTap: () => controller.pickLogo(context),
                              child: Container(
                                height: 150.h,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: controller.selectedLogo.value != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8.r),
                                        child: Image.file(
                                          controller.selectedLogo.value!,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                          errorBuilder: (context, error, stackTrace) {
                                            print("Error loading image: $error");
                                            return Center(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.error_outline,
                                                    size: 40.sp,
                                                    color: Colors.red.shade400,
                                                  ),
                                                  SizedBox(height: 8.h),
                                                  Text(
                                                    'Error loading image: ${error.toString().substring(0, math.min(error.toString().length, 50))}',
                                                    style: TextStyle(
                                                      color: Colors.red.shade500,
                                                      fontSize: 12.sp,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      )
                                    : Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.cloud_upload,
                                              size: 40.sp,
                                              color: Colors.grey.shade400,
                                            ),
                                            SizedBox(height: 8.h),
                                            Text(
                                              'Tap to Upload Logo',
                                              style: TextStyle(
                                                color: Colors.grey.shade500,
                                                fontSize: 14.sp,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            )),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        
                        // Color Picker
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Theme Color',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Obx(() => GestureDetector(
                              onTap: () => controller.pickColor(context),
                              child: Container(
                                height: 50.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 50.w,
                                      height: double.infinity,
                                      decoration: BoxDecoration(
                                        color: controller.selectedColor.value,
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(7.r),
                                          bottomLeft: Radius.circular(7.r),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: Text(
                                        controller.themeColorController.text,
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(8.r),
                                      child: Icon(
                                        Icons.color_lens,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                            SizedBox(height: 8.h),
                            Text(
                              'This color will be used throughout your business profile',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        TextFormField(
                          controller: controller.clientCodeController,
                          decoration: InputDecoration(
                            labelText: 'Your Business Code (Optional)',
                            hintText: 'Enter unique code (min 3 characters)',
                            helperText: 'Users will use this code to connect to your business',
                            helperMaxLines: 2,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            prefixIcon: const Icon(Icons.code),
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                      ],
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                }),
                
                SizedBox(height: 32.h),
                
                SizedBox(
                  width: double.infinity,
                  child: Obx(() => ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.register(),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Sign Up'),
                  )),
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Get.offNamed(Routes.LOGIN),
                      child: const Text('Log In'),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildRoleCard({
    required String title,
    required IconData icon,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            children: [
              Icon(
                icon,
                size: 40.sp,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              SizedBox(height: 12.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
} 