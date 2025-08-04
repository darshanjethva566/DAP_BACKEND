import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/profile_controller.dart';
import '../widgets/dynamic_form_field.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'dart:io';

class EditBusinessProfileView extends GetView<ProfileController> {
  const EditBusinessProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Business Profile'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              // Save the profile
              controller.updateBusinessProfile();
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
                // Business logo
                GestureDetector(
                  onTap: () => controller.pickImage(context),
                  child: Obx(() {
                    final hasImage = controller.selectedImage.value != null;
                    final logoUrl = controller.userInfo.value['logoUrl'];
                    
                    // Check if we have a selected image or an existing logo URL
                    Widget? backgroundImageWidget;
                    if (hasImage) {
                      backgroundImageWidget = CircleAvatar(
                        radius: 50.r,
                        backgroundImage: FileImage(controller.selectedImage.value!),
                      );
                    } else if (logoUrl != null && logoUrl.isNotEmpty) {
                      // Check if the logoUrl is a network URL or a local file path
                      if (logoUrl.startsWith('http')) {
                        backgroundImageWidget = CircleAvatar(
                          radius: 50.r,
                          backgroundImage: NetworkImage(logoUrl),
                        );
                      } else {
                        // Try to load from local file path if it exists
                        final file = File(logoUrl);
                        if (file.existsSync()) {
                          backgroundImageWidget = CircleAvatar(
                            radius: 50.r,
                            backgroundImage: FileImage(file),
                          );
                        }
                      }
                    }
                    
                    return backgroundImageWidget ?? CircleAvatar(
                      radius: 50.r,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.business,
                        size: 50.r,
                        color: AppColors.primary,
                      ),
                    );
                  }),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Tap to change business logo',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 24.h),
                
                // Dynamic form fields
                ...controller.businessTemplate.value.fields.map((field) {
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
                  onPressed: controller.updateBusinessProfile,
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