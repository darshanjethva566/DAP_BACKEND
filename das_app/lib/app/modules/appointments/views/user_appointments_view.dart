import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/modules/appointments/controllers/appointments_controller.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/data/services/auth_service.dart';

class UserAppointmentsView extends GetView<AppointmentsController> {
  const UserAppointmentsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get user name and userId from arguments if available
    final arguments = Get.arguments as Map<String, dynamic>?;
    final String userName = arguments?['userName'] as String? ?? 'My';
    final String? userId = arguments?['userId'] as String?;
    final bool isViewingOtherUser = userId != null;
    final isClient = controller.isClient;
    
    // Ensure correct appointments are fetched when this view is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClient && isViewingOtherUser) {
        controller.fetchAppointmentsForUser(userId!);
      } else {
        controller.fetchUserAppointments();
      }
    });
    
    return Scaffold(
      appBar: AppBar(
        title: Text("${userName}'s Appointments"),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
          // Add refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              print("UserAppointmentsView: Manual refresh requested");
              controller.fetchUserAppointments();
            },
            tooltip: 'Refresh appointments',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (controller.appointments.isEmpty) {
          return _buildEmptyState();
        }
        
        return RefreshIndicator(
          onRefresh: () async {
            print("UserAppointmentsView: Pull-to-refresh triggered");
            await controller.fetchUserAppointments();
          },
          child: _buildAppointmentsList(),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(Routes.CREATE_APPOINTMENT),
        child: const Icon(Icons.add),
        tooltip: 'Book New Appointment',
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today,
            size: 80.r,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 16.h),
          Text(
            'No appointments found',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Create your first appointment',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 24.h),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed(Routes.CREATE_APPOINTMENT),
            icon: const Icon(Icons.add),
            label: const Text('Book Appointment'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAppointmentsList() {
    // Group appointments by date
    final groupedAppointments = <String, List<AppointmentModel>>{};
    final dateFormat = DateFormat('yyyy-MM-dd');
    
    // First, group appointments by date
    for (final appointment in controller.appointments) {
      final dateString = dateFormat.format(appointment.dateTime);
      if (!groupedAppointments.containsKey(dateString)) {
        groupedAppointments[dateString] = [];
      }
      groupedAppointments[dateString]!.add(appointment);
    }
    
    // Sort dates chronologically
    final sortedDates = groupedAppointments.keys.toList()
      ..sort((a, b) => dateFormat.parse(a).compareTo(dateFormat.parse(b)));
    
    // Find the next upcoming appointment (first non-completed, non-cancelled future appointment)
    AppointmentModel? nextAppointment;
    final now = DateTime.now();
    for (final appointment in controller.appointments) {
      if (appointment.dateTime.isAfter(now) && 
          !appointment.isCompleted && 
          !appointment.isCancelled) {
        if (nextAppointment == null || 
            appointment.dateTime.isBefore(nextAppointment.dateTime)) {
          nextAppointment = appointment;
        }
      }
    }
    
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        // Next appointment highlight
        if (nextAppointment != null) 
          _buildNextAppointment(nextAppointment),
          
        SizedBox(height: 16.h),
        
        // Date filter chip
        if (controller.selectedDate.value != DateTime.now()) 
          _buildDateFilterChip(),
        
        SizedBox(height: 16.h),
        
        // All appointments by date
        ...sortedDates.map((date) {
          final appointments = groupedAppointments[date]!;
          // Sort appointments by time within the same date
          appointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDateHeader(dateFormat.parse(date)),
              ...appointments.map((appointment) => _buildAppointmentCard(appointment)),
              SizedBox(height: 16.h),
            ],
          );
        }).toList(),
      ],
    );
  }
  
  Widget _buildNextAppointment(AppointmentModel appointment) {
    return Card(
      elevation: 4,
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: Colors.blue.shade200, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Next Appointment',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    _getStatusText(appointment.status),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(Icons.business, size: 16.sp, color: Colors.blue.shade700),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    appointment.serviceName ?? 'Appointment',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Icon(Icons.access_time, size: 16.sp, color: Colors.blue.shade700),
                SizedBox(width: 8.w),
                Text(
                  '${DateFormat('EEEE, MMMM d, yyyy').format(appointment.dateTime)} at ${DateFormat('h:mm a').format(appointment.dateTime)}',
                  style: TextStyle(fontSize: 14.sp),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Icon(Icons.hourglass_bottom, size: 16.sp, color: Colors.blue.shade700),
                SizedBox(width: 8.w),
                Text(
                  'Duration: ${appointment.durationMinutes} minutes',
                  style: TextStyle(fontSize: 14.sp),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () => _showAppointmentDetails(appointment),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                minimumSize: Size(double.infinity, 40.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'View Details',
                style: TextStyle(fontSize: 14.sp, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDateFilterChip() {
    return Wrap(
      children: [
        Chip(
          label: Text(
            'Filtered: ${DateFormat('MMM d, yyyy').format(controller.selectedDate.value)}',
            style: TextStyle(fontSize: 12.sp),
          ),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            controller.changeSelectedDate(DateTime.now());
            controller.fetchAppointments();
          },
          backgroundColor: Colors.blue.shade100,
        ),
      ],
    );
  }
  
  Widget _buildDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final appointmentDate = DateTime(date.year, date.month, date.day);
    
    String headerText;
    if (appointmentDate == today) {
      headerText = 'Today';
    } else if (appointmentDate == today.add(const Duration(days: 1))) {
      headerText = 'Tomorrow';
    } else if (appointmentDate == today.subtract(const Duration(days: 1))) {
      headerText = 'Yesterday';
    } else {
      headerText = DateFormat('EEEE, MMMM d').format(date);
    }
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Text(
        headerText,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
  
  Widget _buildAppointmentCard(AppointmentModel appointment) {
    final Color statusColor = _getStatusColor(appointment.status);
    final bool canCancel = !appointment.isCompleted && !appointment.isCancelled;
    // All users can edit appointments now
    final bool canEdit = !appointment.isCompleted && !appointment.isCancelled;
    
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: statusColor.withOpacity(0.3), width: 1),
      ),
      child: InkWell(
        onTap: () => _showAppointmentDetails(appointment),
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      appointment.serviceName ?? appointment.reason ?? 'Appointment',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      _getStatusText(appointment.status),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16.sp, color: Colors.grey.shade700),
                  SizedBox(width: 8.w),
                  Text(
                    DateFormat('h:mm a').format(appointment.dateTime),
                    style: TextStyle(fontSize: 14.sp),
                  ),
                  SizedBox(width: 16.w),
                  Icon(Icons.hourglass_bottom, size: 16.sp, color: Colors.grey.shade700),
                  SizedBox(width: 8.w),
                  Text(
                    '${appointment.durationMinutes} min',
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ],
              ),
              if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(
                  appointment.notes!,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade800,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              SizedBox(height: 12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (canCancel)
                    OutlinedButton.icon(
                      icon: Icon(Icons.cancel, size: 16.sp, color: Colors.red),
                      label: Text('Cancel', style: TextStyle(color: Colors.red)),
                      onPressed: () => _showCancelConfirmation(appointment.id),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.red.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      ),
                    ),
                  SizedBox(width: 8.w),
                  if (canEdit)
                    OutlinedButton.icon(
                      icon: Icon(Icons.edit, size: 16.sp, color: Colors.blue),
                      label: Text('Edit', style: TextStyle(color: Colors.blue)),
                      onPressed: () => _showEditAppointment(appointment),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.blue.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      ),
                    ),
                  SizedBox(width: 8.w),
                  OutlinedButton.icon(
                    icon: Icon(Icons.delete, size: 16.sp, color: Colors.red),
                    label: Text('Delete', style: TextStyle(color: Colors.red)),
                    onPressed: () => _showDeleteConfirmation(appointment.id),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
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
  
  void _showAppointmentDetails(AppointmentModel appointment) {
    final now = DateTime.now();
    final isPast = appointment.dateTime.isBefore(now);
    final canCancel = !isPast && !appointment.isCompleted && !appointment.isCancelled;
    // All users can edit appointments now
    final bool canEdit = !isPast && !appointment.isCompleted && !appointment.isCancelled;
    
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                appointment.serviceName ?? appointment.reason ?? 'Appointment Details',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
              ),
              SizedBox(height: 4.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(appointment.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  _getStatusText(appointment.status),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: _getStatusColor(appointment.status),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              _buildInfoRow(
                Icons.calendar_today,
                'Date',
                DateFormat('EEEE, MMMM d, yyyy').format(appointment.dateTime),
              ),
              SizedBox(height: 8.h),
              _buildInfoRow(
                Icons.access_time,
                'Time',
                DateFormat('h:mm a').format(appointment.dateTime),
              ),
              SizedBox(height: 8.h),
              _buildInfoRow(
                Icons.hourglass_bottom,
                'Duration',
                '${appointment.durationMinutes} minutes',
              ),
              SizedBox(height: 8.h),
              _buildInfoRow(
                Icons.business,
                'Business',
                appointment.serviceName ?? appointment.reason ?? 'Unknown',
              ),
              if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Text(
                  'Notes:',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  appointment.notes!,
                  style: TextStyle(fontSize: 14.sp),
                ),
              ],
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (canEdit)
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(Icons.edit, size: 16.sp, color: Colors.blue),
                        label: Text('Edit', style: TextStyle(color: Colors.blue)),
                        onPressed: () {
                          Get.back();
                          _showEditAppointment(appointment);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.blue.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                      ),
                    ),
                  if (canEdit && canCancel) SizedBox(width: 8.w),
                  if (canCancel)
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(Icons.cancel, size: 16.sp, color: Colors.red),
                        label: Text('Cancel', style: TextStyle(color: Colors.red)),
                        onPressed: () {
                          Get.back();
                          _showCancelConfirmation(appointment.id);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.red.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: Icon(Icons.delete, size: 16.sp, color: Colors.red),
                  label: Text('Delete Appointment', style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    Get.back();
                    _showDeleteConfirmation(appointment.id);
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.red.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.sp, color: Colors.grey.shade700),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  void _showCancelConfirmation(String appointmentId) {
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
              Get.back();
              controller.cancelAppointment(appointmentId);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
  
  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      controller.changeSelectedDate(picked);
    }
  }
  
  void _showFilterDialog(BuildContext context) {
    final statusOptions = [
      'All',
      'Pending',
      'Confirmed',
      'Completed',
      'Cancelled',
    ];
    
    RxString selected = (controller.selectedStatus.value?.capitalize ?? 'All').obs;
    
    Get.dialog(
      AlertDialog(
        title: const Text('Filter Appointments'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Status',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Obx(() => Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: statusOptions.map((status) {
                  return ChoiceChip(
                    label: Text(status),
                    selected: selected.value == status,
                    onSelected: (isSelected) {
                      if (isSelected) {
                        selected.value = status;
                      }
                    },
                  );
                }).toList(),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final filter = selected.value == 'All' ? null : selected.value.toLowerCase();
              Get.back();
              print("Applying filter: $filter");
              controller.filterByStatus(filter);
              if (!controller.isClient) {
                // For regular users, apply filter to their appointments
                if (filter == null) {
                  controller.fetchUserAppointments();
                } else {
                  // Filter the appointments list locally if API doesn't support filtering
                  controller.appointments.value = controller.appointments
                      .where((a) => a.status.toString().toLowerCase().contains(filter))
                      .toList();
                  controller.appointments.refresh();
                }
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
  
  void _showDeleteConfirmation(String appointmentId) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Appointment'),
        content: const Text('Are you sure you want to delete this appointment? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteAppointment(appointmentId);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  
  void _showEditAppointment(AppointmentModel appointment) {
    // Allow all users to edit appointments since backend permissions are updated
    try {
      // Pre-populate the form with existing values
      controller.reasonController.text = appointment.serviceName ?? appointment.reason ?? '';
      
      // Handle date and time with null safety
      if (appointment.dateTime != null) {
        controller.selectedTime.value = DateFormat('h:mm a').format(appointment.dateTime);
        controller.selectedDate.value = appointment.dateTime;
      } else {
        // If dateTime is null, use the current date/time as fallback
        final now = DateTime.now();
        controller.selectedTime.value = DateFormat('h:mm a').format(now);
        controller.selectedDate.value = now;
        
        print("Warning: Appointment dateTime was null when editing, using current time as fallback");
      }
      
      Get.toNamed(Routes.CREATE_APPOINTMENT, arguments: {
        'isEditing': true,
        'appointmentId': appointment.id,
      });
    } catch (e) {
      print("Error preparing appointment edit: $e");
      Get.snackbar(
        'Error',
        'Could not edit appointment: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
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
      case AppointmentStatus.noShow:
        return 'No Show';
      default:
        return 'Unknown';
    }
  }
  
  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.confirmed:
        return Colors.blue;
      case AppointmentStatus.completed:
        return Colors.green;
      case AppointmentStatus.cancelled:
        return Colors.red;
      case AppointmentStatus.noShow:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
} 