import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:das_app/app/modules/appointments/controllers/appointments_controller.dart';
import 'package:das_app/app/routes/app_pages.dart';

class CreateAppointmentView extends GetView<AppointmentsController> {
  const CreateAppointmentView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Fetch available slots after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchAvailableSlotsForSelectedDate();
    });
    // Check if we are in edit mode from arguments when this page appears
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = Get.arguments;
      if (args != null && args['isEditing'] == true && args['appointmentId'] != null) {
        print("CREATE VIEW: Edit mode detected with ID: "+args['appointmentId'].toString());
        controller.isEditing.value = true;
        controller.currentAppointmentId.value = args['appointmentId'];
      } else {
        print("CREATE VIEW: Create mode (not editing)");
        // Ensure we're in create mode if no edit parameters
        controller.isEditing.value = false;
        controller.currentAppointmentId.value = null;
      }
    });
    
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(controller.isEditing.value 
            ? 'Update Appointment' 
            : 'Book Appointment')),
        elevation: 0,
      ),
      body: Obx(() => controller.isLoading.value
        ? const Center(child: CircularProgressIndicator())
        : _buildForm(context)),
    );
  }
  
  Widget _buildForm(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Date Selector
          _buildDateSelector(context),
          SizedBox(height: 16.h),
          
          // Time Selector
          _buildTimeSelector(context),
          SizedBox(height: 16.h),
          
          // Reason Field
          TextFormField(
            controller: controller.reasonController,
            decoration: InputDecoration(
              labelText: 'Reason for Visit',
              hintText: 'Briefly describe your reason',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              prefixIcon: const Icon(Icons.note),
            ),
            maxLines: 3,
          ),
          SizedBox(height: 24.h),
          
          // Submit Button
          ElevatedButton(
            onPressed: controller.isLoading.value 
              ? null 
              : () => controller.createAppointment(),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Obx(() => Text(
              controller.isEditing.value ? 'Update Appointment' : 'Book Appointment',
              style: TextStyle(fontSize: 16.sp),
            )),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDateSelector(BuildContext context) {
    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Appointment Date',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          prefixIcon: const Icon(Icons.calendar_today),
        ),
        child: Obx(() => Text(
          DateFormat('EEEE, MMMM d, yyyy').format(controller.selectedDate.value),
          style: TextStyle(fontSize: 16.sp),
        )),
      ),
    );
  }
  
  Widget _buildTimeSelector(BuildContext context) {
    return Obx(() {
      final slots = controller.availableSlots;
      final isLoading = controller.isFetchingSlots.value;
      // Reset selectedTime if not in slots
      if (!slots.contains(controller.selectedTime.value)) {
        controller.selectedTime.value = null;
      }
      if (isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (slots.isEmpty) {
        return InputDecorator(
          decoration: InputDecoration(
            labelText: 'Preferred Time',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            prefixIcon: const Icon(Icons.access_time),
          ),
          child: const Text('No slot available for the day', style: TextStyle(color: Colors.red)),
        );
      }
      return InputDecorator(
        decoration: InputDecoration(
          labelText: 'Preferred Time',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          prefixIcon: const Icon(Icons.access_time),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: controller.selectedTime.value,
            hint: const Text('Select a time'),
            isExpanded: true,
            onChanged: (newValue) {
              controller.selectedTime.value = newValue;
            },
            items: slots.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
        ),
      );
    });
  }
  
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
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
} 