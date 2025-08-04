import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/modules/appointments/controllers/appointments_controller.dart';
import 'package:intl/intl.dart';

// Extension to get the string representation of AppointmentStatus enum
extension AppointmentStatusExtension on AppointmentStatus {
  String get displayName {
    final name = toString().split('.').last;
    return name.substring(0, 1).toUpperCase() + name.substring(1);
  }
}

class UserDetailView extends StatelessWidget {
  final UserModel user;
  final AppointmentsController appointmentsController = Get.find<AppointmentsController>();

  UserDetailView({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize with today's date
    final selectedDate = DateTime.now().obs;
    
    // Load appointments for this user on initialization
    fetchAppointmentsForUser(user.id, selectedDate.value);

    return Scaffold(
      appBar: AppBar(
        title: Text(user.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedDate.value,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) {
                selectedDate.value = picked;
                fetchAppointmentsForUser(user.id, picked);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User header with profile image
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50.r,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      user.name.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    user.name,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 32.h),
            
            // User Info Section
            _buildSection('User Information', [
              _buildListTile('Email', user.email, Icons.email),
              _buildListTile('Phone', user.phone ?? 'Not provided', Icons.phone),
              _buildListTile('Role', user.role.capitalizeFirst ?? user.role, Icons.badge),
            ]),
            
            SizedBox(height: 24.h),
            
            // Appointments section
            _buildSection(
              'Appointments',
              [
                Obx(() {
                  final isLoading = appointmentsController.isLoading.value;
                  final appointments = appointmentsController.appointments;
                  
                  if (isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  
                  if (appointments.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 48.sp,
                            color: AppColors.textSecondary.withOpacity(0.5),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No appointments found for this date',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  
                  return Column(
                    children: appointments.map((appointment) {
                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 8.h),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(appointment.status),
                            child: Icon(
                              _getStatusIcon(appointment.status),
                              color: Colors.white,
                              size: 20.sp,
                            ),
                          ),
                          title: Text(
                            DateFormat('dd MMM yyyy').format(appointment.dateTime),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4.h),
                              Text('Time: ${DateFormat('h:mm a').format(appointment.dateTime)}'),
                              Text('Reason: ${appointment.reason ?? appointment.title}'),
                              Text('Status: ${appointment.status.displayName}'),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: Icon(Icons.arrow_forward_ios, size: 16.sp),
                          onTap: () {
                            // Navigate to detailed appointment view if needed
                          },
                        ),
                      );
                    }).toList(),
                  );
                }),
              ],
            ),
            
            SizedBox(height: 24.h),
            
            // Create appointment button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Navigate to create appointment page with pre-selected user
                  Get.toNamed('/appointments/create', arguments: {'selectedUserId': user.id});
                },
                icon: const Icon(Icons.add),
                label: const Text('Book Appointment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ),
          ],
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
        ...children,
      ],
    );
  }
  
  Widget _buildListTile(String title, String subtitle, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
  
  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.completed:
        return Colors.green;
      case AppointmentStatus.cancelled:
        return Colors.red;
      case AppointmentStatus.noShow:
        return Colors.purple;
      case AppointmentStatus.confirmed:
        return Colors.blue;
      default:
        return Colors.blue;
    }
  }
  
  IconData _getStatusIcon(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Icons.schedule;
      case AppointmentStatus.completed:
        return Icons.check_circle;
      case AppointmentStatus.cancelled:
        return Icons.cancel;
      case AppointmentStatus.noShow:
        return Icons.priority_high;
      case AppointmentStatus.confirmed:
        return Icons.event_available;
      default:
        return Icons.event;
    }
  }
  
  void fetchAppointmentsForUser(String userId, DateTime date) {
    appointmentsController.fetchAppointments(
      date: date,
      userId: userId,
    );
  }
} 