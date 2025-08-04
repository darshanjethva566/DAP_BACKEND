import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/auth_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/global_widgets/custom_button.dart';
import 'package:das_app/app/global_widgets/custom_text_field.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Create Account',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Form(
              key: controller.registerFormKey.value,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h),
                  
                  // Name
                  CustomTextField(
                    controller: controller.nameController,
                    labelText: 'Name',
                    hintText: 'Enter your full name',
                    prefixIcon: Icons.person_outline,
                    validator: controller.validateName,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 16.h),
                  
                  // Email
                  CustomTextField(
                    controller: controller.emailController,
                    labelText: 'Email',
                    hintText: 'Enter your email address',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: controller.validateEmail,
                  ),
                  SizedBox(height: 16.h),
                  
                  // Phone
                  CustomTextField(
                    controller: controller.phoneController,
                    labelText: 'Phone',
                    hintText: 'Enter your phone number',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: controller.validatePhone,
                  ),
                  SizedBox(height: 16.h),
                  
                  // Password
                  CustomTextField(
                    controller: controller.passwordController,
                    labelText: 'Password',
                    hintText: 'Create a password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: controller.validatePassword,
                  ),
                  SizedBox(height: 24.h),
                  
                  // Role selection
                  Text(
                    'I am a:',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Obx(() => Row(
                    children: controller.roleOptions
                        .map(
                          (role) => Padding(
                            padding: EdgeInsets.only(right: 16.w),
                            child: InkWell(
                              onTap: () {
                                controller.selectedRole.value = role;
                              },
                              child: Row(
                                children: [
                                  Radio<String>(
                                    value: role,
                                    groupValue: controller.selectedRole.value,
                                    onChanged: (value) {
                                      controller.selectedRole.value = value!;
                                    },
                                    activeColor: AppColors.primary,
                                  ),
                                  Text(
                                    role.capitalizeFirst!,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  )),
                  SizedBox(height: 16.h),
                  
                  // Client-specific fields
                  Obx(() => controller.selectedRole.value == 'client'
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              controller: controller.clientCodeController,
                              labelText: 'Client Code',
                              hintText: 'Enter unique client code',
                              prefixIcon: Icons.code,
                              validator: controller.validateClientCode,
                            ),
                            SizedBox(height: 16.h),
                            CustomTextField(
                              controller: controller.clientBusinessNameController,
                              labelText: 'Business Name',
                              hintText: 'Enter your business name',
                              prefixIcon: Icons.business,
                              validator: controller.validateClientBusinessName,
                            ),
                            SizedBox(height: 24.h),
                          ],
                        )
                      : const SizedBox()),
                  
                  // Register Button
                  Obx(() => CustomButton(
                    text: 'Register',
                    onPressed: controller.register,
                    isLoading: controller.isLoading.value,
                  )),
                  SizedBox(height: 16.h),
                  
                  // Login link
                  Center(
                    child: TextButton(
                      onPressed: () => Get.offNamed(Routes.LOGIN),
                      child: RichText(
                        text: TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: 'Login',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
} 