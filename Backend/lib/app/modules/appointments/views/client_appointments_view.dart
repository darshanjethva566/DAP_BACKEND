import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:das_app/app/modules/appointments/controllers/appointments_controller.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class ClientAppointmentsView extends GetView<AppointmentsController> {
  const ClientAppointmentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterOptions(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchAppointments(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Calendar
          _buildCalendar(),
          
          // Appointment List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              
              if (controller.appointmentsByDate.isEmpty) {
                return _buildEmptyState();
              }
              
              return _buildAppointmentsList(controller.appointmentsByDate);
            }),
          ),
        ],
      ),
    
    );
  }
  
  Widget _buildCalendar() {
    return Card(
      margin: EdgeInsets.all(16.w),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Obx(() => TableCalendar(
          firstDay: DateTime.now().subtract(const Duration(days: 30)),
          lastDay: DateTime.now().add(const Duration(days: 365)),
          focusedDay: controller.selectedDate.value,
          calendarFormat: CalendarFormat.week,
          startingDayOfWeek: StartingDayOfWeek.monday,
          headerStyle: HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          calendarStyle: CalendarStyle(
            selectedDecoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            todayDecoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            weekendTextStyle: TextStyle(
              color: AppColors.error,
            ),
            outsideDaysVisible: false,
          ),
          selectedDayPredicate: (day) {
            return isSameDay(controller.selectedDate.value, day);
          },
          onDaySelected: (selectedDay, focusedDay) {
            controller.changeDate(selectedDay);
          },
          eventLoader: (day) {
            return controller.appointments
                .where((appointment) => isSameDay(appointment.date, day))
                .toList();
          },
        )),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy,
            size: 64.sp,
            color: AppColors.primary.withOpacity(0.5),
          ),
          SizedBox(height: 16.h),
          Text(
            'No appointments for this day',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Select another date or check your settings',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAppointmentsList(List<AppointmentModel> appointments) {
    // Group appointments by time slots
    final groupedAppointments = <String, List<AppointmentModel>>{};
    
    for (final appointment in appointments) {
      final timeKey = DateFormat('hh:mm a').format(appointment.date);
      if (!groupedAppointments.containsKey(timeKey)) {
        groupedAppointments[timeKey] = [];
      }
      groupedAppointments[timeKey]!.add(appointment);
    }
    
    // Sort time slots
    final sortedTimeSlots = groupedAppointments.keys.toList()
      ..sort((a, b) {
        return DateFormat('hh:mm a').parse(a).compareTo(DateFormat('hh:mm a').parse(b));
      });
    
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: sortedTimeSlots.length,
      itemBuilder: (context, index) {
        final timeSlot = sortedTimeSlots[index];
        final appointmentsInSlot = groupedAppointments[timeSlot]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                children: [
                  Container(
                    width: 64.w,
                    alignment: Alignment.center,
                    child: Text(
                      timeSlot,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: AppColors.primary.withOpacity(0.3),
                      thickness: 1,
                    ),
                  ),
                ],
              ),
            ),
            ...appointmentsInSlot.map((appointment) => _buildAppointmentCard(appointment)).toList(),
          ],
        );
      },
    );
  }
  
  Widget _buildAppointmentCard(AppointmentModel appointment) {
    return Card(
      margin: EdgeInsets.only(bottom: 16.h, left: 32.w),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: InkWell(
        onTap: () => _showAppointmentDetails(appointment),
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: _getStatusColor(appointment.status).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        appointment.userName.isNotEmpty 
                            ? appointment.userName[0].toUpperCase() 
                            : '?',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(appointment.status),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.userName,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          appointment.serviceName,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Duration: ${appointment.duration} min',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(appointment.status),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (appointment.status == AppointmentStatus.pending)
                    _buildActionButton(
                      'Confirm',
                      AppColors.primary,
                      Icons.check,
                      () => controller.confirmAppointment(appointment),
                    ),
                  if (appointment.status == AppointmentStatus.confirmed)
                    _buildActionButton(
                      'Complete',
                      AppColors.success,
                      Icons.done_all,
                      () => controller.completeAppointment(appointment),
                    ),
                  if (appointment.status == AppointmentStatus.pending || 
                      appointment.status == AppointmentStatus.confirmed)
                    SizedBox(width: 8.w),
                  if (appointment.status == AppointmentStatus.pending || 
                      appointment.status == AppointmentStatus.confirmed)
                    _buildActionButton(
                      'Cancel',
                      AppColors.error,
                      Icons.close,
                      () => _showCancelConfirmation(appointment),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildActionButton(
    String label, 
    Color color, 
    IconData icon, 
    VoidCallback onPressed
  ) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 16.sp,
        color: color,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp,
          color: color,
        ),
      ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      ),
    );
  }
  
  Widget _buildStatusBadge(AppointmentStatus status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        _getStatusText(status),
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: _getStatusColor(status),
        ),
      ),
    );
  }
  
  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.confirmed:
        return AppColors.primary;
      case AppointmentStatus.completed:
        return AppColors.success;
      case AppointmentStatus.cancelled:
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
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
      default:
        return 'Unknown';
    }
  }
  
  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  void _showAppointmentDetails(AppointmentModel appointment) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Appointment Details',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildDetailRow('Client', appointment.userName),
            _buildDetailRow('Phone', appointment.userPhone ?? 'Not provided'),
            _buildDetailRow('Service', appointment.serviceName),
            _buildDetailRow('Date', DateFormat('MMM dd, yyyy').format(appointment.date)),
            _buildDetailRow('Time', DateFormat('hh:mm a').format(appointment.date)),
            _buildDetailRow('Duration', '${appointment.duration} minutes'),
            _buildDetailRow('Price', '\$${appointment.price.toStringAsFixed(2)}'),
            _buildDetailRow('Status', _getStatusText(appointment.status)),
            _buildDetailRow('Notes', appointment.notes ?? 'No notes'),
            SizedBox(height: 24.h),
            if (appointment.status == AppointmentStatus.pending || 
                appointment.status == AppointmentStatus.confirmed)
              Row(
                children: [
                  if (appointment.status == AppointmentStatus.pending)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          controller.confirmAppointment(appointment);
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Confirm'),
                      ),
                    ),
                  if (appointment.status == AppointmentStatus.confirmed)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          controller.completeAppointment(appointment);
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Mark as Completed'),
                      ),
                    ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back();
                        _showCancelConfirmation(appointment);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: const Text('Cancel Appointment'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showCancelConfirmation(AppointmentModel appointment) {
    Get.dialog(
      AlertDialog(
        title: const Text('Cancel Appointment'),
        content: const Text('Are you sure you want to cancel this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              // Cancel appointment logic
              controller.cancelAppointment(appointment);
              Get.back();
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }
  
  void _showFilterOptions(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Appointments',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: controller.filterOptions.map((filter) {
                return Obx(() {
                  final isSelected = controller.selectedFilter.value == filter;
                  return FilterChip(
                    label: Text(filter.capitalizeFirst!),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withOpacity(0.1),
                    checkmarkColor: AppColors.primary,
                    onSelected: (selected) {
                      if (selected) {
                        controller.changeFilter(filter);
                      }
                    },
                  );
                });
              }).toList(),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
} 