import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../profile/controllers/profile_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/core/utils/picker_utils.dart';
import 'dart:io';

class ClientBusinessProfileView extends StatelessWidget {
  final ProfileController controller = Get.put(ProfileController());

  ClientBusinessProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Business Profile'),
      ),
      body: Obx(() {
        final user = controller.userInfo.value;
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final TextEditingController nameController = TextEditingController(text: user['clientBusinessName'] ?? '');
        final TextEditingController durationController = TextEditingController(text: (user['appointmentDuration'] ?? '').toString());
        final TextEditingController colorController = TextEditingController(text: user['themeColor'] ?? '');
        final String logoUrl = user['logoUrl'] ?? '';
        final String? fullLogoUrl = (logoUrl.isNotEmpty && !logoUrl.startsWith('http'))
            ? 'https://your-server.com/uploads/' + logoUrl
            : logoUrl;
        final Rx<Color> selectedColor = (user['themeColor'] != null && user['themeColor'].isNotEmpty)
            ? Rx<Color>(Color(int.parse(user['themeColor'].replaceFirst('#', '0xff'))))
            : Rx<Color>(AppColors.primary);
        final TextEditingController maxAppointmentsController = TextEditingController(text: (user['appointmentLimit'] ?? '').toString());
        final TextEditingController phoneController = TextEditingController(text: user['phone'] ?? '');
        final TextEditingController emailController = TextEditingController(text: user['email'] ?? '');
        final TextEditingController startTimeController = TextEditingController(text: user['businessStartTime'] ?? '');
        String? pickedImagePath;

        // Helper to get full logo URL
        String? getFullLogoUrl(String? logoUrl) {
          const String baseUrl = 'https://yourserver.com/uploads/'; // <-- replace with your real server
          if (logoUrl == null || logoUrl.isEmpty) return null;
          if (logoUrl.startsWith('http')) return logoUrl;
          return baseUrl + logoUrl;
        }

        return StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(24.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Business Name',
                      prefixIcon: Icon(Icons.business),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: durationController,
                    decoration: const InputDecoration(
                      labelText: 'Appointment Duration (minutes)',
                      prefixIcon: Icon(Icons.timer),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 16.h),
                  Obx(() => GestureDetector(
                    onTap: () async {
                      final color = await PickerUtils.showColorPickerDialog(context, initialColor: selectedColor.value);
                      if (color != null) {
                        selectedColor.value = color;
                        colorController.text = '#${color.value.toRadixString(16).substring(2)}';
                      }
                    },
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
                              color: selectedColor.value,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(7.r),
                                bottomLeft: Radius.circular(7.r),
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Text(
                              colorController.text,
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
                  SizedBox(height: 16.h),
                  TextField(
                    controller: maxAppointmentsController,
                    decoration: const InputDecoration(
                      labelText: 'Max Appointments Per Day',
                      prefixIcon: Icon(Icons.event_available),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Business Phone Number',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Business Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: startTimeController,
                    decoration: const InputDecoration(
                      labelText: 'Business Start Time',
                      prefixIcon: Icon(Icons.access_time),
                    ),
                    keyboardType: TextInputType.text,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) {
                        startTimeController.text = picked.format(context);
                      }
                    },
                    readOnly: true,
                  ),
                  SizedBox(height: 16.h),
                  GestureDetector(
                    onTap: () async {
                      final picked = await PickerUtils.pickImageFromGallery();
                      if (picked != null) {
                        setState(() {
                          pickedImagePath = picked.path;
                        });
                      }
                    },
                    child: Container(
                      height: 120.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Builder(
                        builder: (context) {
                          final String? displayLogoUrl = getFullLogoUrl(pickedImagePath ?? logoUrl);
                          if (displayLogoUrl != null) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.network(
                                displayLogoUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) => Center(
                                  child: Icon(Icons.store, size: 48.sp, color: Colors.grey.shade400),
                                ),
                              ),
                            );
                          } else {
                            return Center(
                              child: Icon(Icons.store, size: 48.sp, color: Colors.grey.shade400),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final name = nameController.text.trim();
                        final duration = int.tryParse(durationController.text.trim()) ?? 30;
                        final color = colorController.text.trim();
                        final logo = pickedImagePath ?? logoUrl;
                        final maxAppointments = int.tryParse(maxAppointmentsController.text.trim()) ?? 10;
                        user['appointmentLimit'] = maxAppointments;
                        user['logoUrl'] = logo;
                        user['phone'] = phoneController.text.trim();
                        user['email'] = emailController.text.trim();
                        user['businessStartTime'] = startTimeController.text.trim();
                        await controller.updateBusinessProfile();
                      },
                      child: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
} 