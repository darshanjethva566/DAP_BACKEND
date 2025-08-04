import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/routes/app_pages.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final Function(String)? onStatusChange;
  final Function()? onDelete;
  final bool isClient; // true for client view, false for user view
  final bool showClientInfo; // whether to show client info (for user view)

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onStatusChange,
    this.onDelete,
    required this.isClient,
    this.showClientInfo = false,
  });

  @override
  Widget build(BuildContext context) {
    // Get the appropriate status color
    final statusColor = _getStatusColor(appointment.status);
    
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: statusColor.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () => Get.toNamed(
          Routes.APPOINTMENT_DETAILS,
          arguments: {'appointmentId': appointment.id},
        ),
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with time and status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16.sp,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${appointment.time ?? 'Unknown'} ${appointment.estimatedTime != null ? '(Est. Wait: ${appointment.estimatedTime})' : ''}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  _buildStatusChip(appointment.status, statusColor),
                ],
              ),
              SizedBox(height: 12.h),
              
              // Show client info for user view
              if (showClientInfo && appointment.client != null) ...[
                _buildInfoRow(
                  icon: Icons.business,
                  title: 'Service Provider',
                  value: appointment.client!.clientBusinessName ?? 'Unknown',
                ),
                SizedBox(height: 8.h),
              ],
              
              // Show user info for client view
              if (isClient && appointment.user != null) ...[
                _buildInfoRow(
                  icon: Icons.person,
                  title: 'Customer',
                  value: appointment.user!.name ?? 'Unknown',
                ),
                SizedBox(height: 8.h),
                _buildInfoRow(
                  icon: Icons.phone,
                  title: 'Phone',
                  value: appointment.user!.phone ?? 'No phone',
                ),
                SizedBox(height: 8.h),
              ],
              
              // Appointment number for client view
              if (isClient && appointment.appointmentNumber != null) ...[
                _buildInfoRow(
                  icon: Icons.confirmation_number,
                  title: 'Appointment #',
                  value: appointment.appointmentNumber.toString(),
                ),
                SizedBox(height: 8.h),
              ],
              
              // Reason for appointment
              _buildInfoRow(
                icon: Icons.description,
                title: 'Reason',
                value: appointment.reason ?? 'No reason provided',
              ),
              
              SizedBox(height: 12.h),
              
              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Status change dropdown for client view
                  if (isClient && onStatusChange != null) ...[
                    DropdownButton<String>(
                      value: appointment.status,
                      underline: const SizedBox.shrink(),
                      icon: const Icon(Icons.arrow_drop_down),
                      elevation: 16,
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          onStatusChange!(newValue);
                        }
                      },
                      items: ['pending', 'completed', 'cancelled', 'emergency']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value.capitalizeFirst!,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: _getStatusColor(value),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(width: 8.w),
                  ],
                  
                  // Delete/Cancel button
                  if (onDelete != null)
                    TextButton.icon(
                      onPressed: onDelete,
                      icon: Icon(
                        isClient ? Icons.delete : Icons.cancel,
                        size: 16.sp,
                        color: AppColors.error,
                      ),
                      label: Text(
                        isClient ? 'Delete' : 'Cancel',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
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
        Icon(
          icon,
          size: 16.sp,
          color: AppColors.textSecondary,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildStatusChip(String? status, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        (status ?? 'Unknown').capitalizeFirst!,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
  
  Color _getStatusColor(String? status) {
    switch (status) {
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'emergency':
        return AppColors.warning;
      case 'pending':
      default:
        return AppColors.info;
    }
  }
} 