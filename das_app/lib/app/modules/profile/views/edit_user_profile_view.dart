import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/profile_controller.dart';
import '../widgets/dynamic_form_field.dart';
import 'package:das_app/app/core/values/app_colors.dart';

class EditUserProfileView extends GetView<ProfileController> {
  const EditUserProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              // Save the profile
              controller.updateUserProfile();
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        
        return SingleChildScrollView(
          padding: EdgeInsets.all(16.r),
          child: Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile image
                GestureDetector(
                  onTap: () => controller.pickImage(context),
                  child: Obx(() {
                    final hasImage = controller.selectedImage.value != null;
                    return CircleAvatar(
                      radius: 50.r,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      backgroundImage: hasImage
                          ? FileImage(controller.selectedImage.value!)
                          : null,
                      child: !hasImage
                          ? Icon(
                              Icons.person,
                              size: 50.r,
                              color: AppColors.primary,
                            )
                          : null,
                    );
                  }),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Tap to change profile picture',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 24.h),
                
                // Dynamic form fields
                ...controller.userTemplate.value.fields.map((field) {
                  final textController = controller.textControllers[field.id];
                  if (textController == null) return const SizedBox.shrink();
                  
                  return DynamicFormField(
                    field: field,
                    controller: textController,
                    onDatePick: controller.pickDate,
                    onTimePick: controller.pickTime,
                    onColorPick: controller.pickColor,
                  );
                }).toList(),
                
                SizedBox(height: 32.h),
                ElevatedButton(
                  onPressed: controller.updateUserProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
} 