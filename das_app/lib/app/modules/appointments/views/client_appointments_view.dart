import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/appointments_controller.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:intl/intl.dart';

class ClientAppointmentsView extends GetView<AppointmentsController> {
  const ClientAppointmentsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Fetch today's appointments on tab open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.appointments.isEmpty && !controller.isLoading.value) {
        controller.fetchAllAppointmentsForDate(controller.selectedDate.value);
      }
    });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: controller.selectedDate.value,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                controller.selectedDate.value = picked;
                controller.fetchAllAppointmentsForDate(picked);
              }
            },
            tooltip: 'Pick date',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        
        // Show selected date above the list
        final selectedDateStr = DateFormat('EEEE, MMM d, yyyy').format(controller.selectedDate.value);
        
        if (controller.appointments.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 32.h),
              Text(selectedDateStr, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
              SizedBox(height: 24.h),
              Icon(Icons.calendar_today, size: 64.sp, color: AppColors.textLight),
              SizedBox(height: 16.h),
              Text(
                'No appointments yet',
                style: TextStyle(fontSize: 18.sp, color: AppColors.textSecondary),
              ),
            ],
          );
        }
        
        final sortedAppointments = List<AppointmentModel>.from(controller.appointments)
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
        
        return Column(
          children: [
            SizedBox(height: 16.h),
            Text(selectedDateStr, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 8.h),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16.r),
                itemCount: sortedAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = sortedAppointments[index];
                  return Card(
                    margin: EdgeInsets.only(bottom: 16.h),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(16.r),
                      title: Text(
                        appointment.userName ?? appointment.title,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4.h),
                          Text(DateFormat('h:mm a').format(appointment.dateTime)),
                          SizedBox(height: 4.h),
                          Text(_getStatusText(appointment.status)),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (appointment.isUpcoming)
                            IconButton(
                              icon: Icon(Icons.check_circle, color: AppColors.success),
                              tooltip: 'Mark as Done',
                              onPressed: () => controller.updateAppointmentStatus(
                                appointment.id, 'completed'),
                            ),
                          if (appointment.isUpcoming)
                            IconButton(
                              icon: Icon(Icons.cancel, color: AppColors.error),
                              tooltip: 'Cancel',
                              onPressed: () => controller.updateAppointmentStatus(
                                appointment.id, 'cancelled'),
                            ),
                        ],
                      ),
                      onTap: () {
                        _showAppointmentDetails(context, appointment);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.snackbar('Coming Soon', 'Add appointment feature coming soon');
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
  
  String _getStatusText(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.noShow:
        return 'No Show';
      default:
        return 'Unknown';
    }
  }
  
  void _showAppointmentDetails(BuildContext context, AppointmentModel appointment) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appointment.title,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            _buildInfoRow('Date', DateFormat('EEEE, MMMM d, yyyy').format(appointment.dateTime)),
            _buildInfoRow('Time', DateFormat('h:mm a').format(appointment.dateTime)),
            _buildInfoRow('Duration', '${appointment.durationMinutes} minutes'),
            _buildInfoRow('Status', _getStatusText(appointment.status)),
            if (appointment.userName != null)
              _buildInfoRow('Client', appointment.userName!),
            if (appointment.notes != null && appointment.notes!.isNotEmpty)
              _buildInfoRow('Notes', appointment.notes!),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                if (appointment.isUpcoming) ...[
                  _buildActionButton(
                    'Complete',
                    Icons.check_circle,
                    AppColors.success,
                    () => _updateStatus(appointment, AppointmentStatus.completed),
                  ),
                  _buildActionButton(
                    'Cancel',
                    Icons.cancel,
                    AppColors.error,
                    () => _updateStatus(appointment, AppointmentStatus.cancelled),
                  ),
                ],
                if (appointment.isCompleted && !appointment.hasPrescription)
                  _buildActionButton(
                    'Add Prescription',
                    Icons.medication,
                    AppColors.primary,
                    () => _addPrescription(appointment),
                  ),
                if (appointment.hasPrescription)
                  _buildActionButton(
                    'View Prescription',
                    Icons.description,
                    AppColors.primary,
                    () => _viewPrescription(appointment),
                  ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20.sp),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _updateStatus(AppointmentModel appointment, AppointmentStatus status) {
    Get.back(); // Close bottom sheet
    controller.updateAppointmentStatus(appointment.id, status.toString().split('.').last);
  }
  
  void _addPrescription(AppointmentModel appointment) {
    Get.back(); // Close bottom sheet
    Get.snackbar('Coming Soon', 'Add prescription feature coming soon');
  }
  
  void _viewPrescription(AppointmentModel appointment) {
    Get.back(); // Close bottom sheet
    Get.snackbar('Prescription', 'Viewing prescription details', snackPosition: SnackPosition.BOTTOM);
  }
} 