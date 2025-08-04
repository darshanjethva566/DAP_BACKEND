import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/repositories/appointments_repository.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:intl/intl.dart';
import 'dart:convert';

class AppointmentsController extends GetxController {
  final AppointmentsRepository repository;
  final AuthService _authService = Get.find<AuthService>();
  
  AppointmentsController({AppointmentsRepository? repository}) 
      : this.repository = repository ?? Get.find<AppointmentsRepository>();
  
  // Loading state
  final isLoading = false.obs;
  
  // Selected date for calendar view
  final selectedDate = DateTime.now().obs;
  
  // Appointments list
  final appointments = <AppointmentModel>[].obs;
  
  // Filter by status
  final selectedStatus = Rx<String?>(null);
  
  // Form controllers
  final reasonController = TextEditingController();
  final selectedTime = Rx<String?>(null);
  
  // Editing state
  final isEditing = false.obs;
  final currentAppointmentId = Rx<String?>(null);
  
  // Business info (for display purposes)
  final selectedBusinessName = ''.obs;
  
  // Observable for available slots
  final availableSlots = <String>[].obs;
  final isFetchingSlots = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    
    // Check if we're editing an existing appointment
    final arguments = Get.arguments;
    if (arguments != null && arguments['isEditing'] == true) {
      isEditing.value = true;
      currentAppointmentId.value = arguments['appointmentId'];
      print("Editing appointment with ID: ${currentAppointmentId.value}");
    }
    
    // Fetch the appropriate appointments based on user role
    if (_authService.isClient) {
      fetchAppointments();
    } else {
      fetchUserAppointments();
    }
  }
  
  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }
  
  // Date helpers
  void changeSelectedDate(DateTime date) {
    selectedDate.value = date;
    fetchAppointments(date: date);
    fetchAvailableSlotsForSelectedDate(); // Fetch slots when date changes
  }
  
  String formatDate(DateTime date) {
    return DateFormat('EEE, MMM d, yyyy').format(date);
  }
  
  String formatTime(String time) {
    // Handle formatting if needed
    return time;
  }
  
  // Fetch appointments based on user role
  Future<void> fetchAppointments({DateTime? date, String? status, String? userId}) async {
    isLoading.value = true;
    try {
      final fetchedAppointments = await repository.getAppointments(
        date: date ?? selectedDate.value,
        status: status ?? selectedStatus.value,
        userId: userId,
      );
      
      appointments.value = fetchedAppointments;
    } catch (e) {
      _handleError(e, 'Failed to load appointments');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Filter appointments by status
  void filterByStatus(String? status) {
    selectedStatus.value = status;
    fetchAppointments(status: status);
  }
  
  // Create a new appointment
  Future<void> createAppointment() async {
    // Check if we're editing an existing appointment
    if (isEditing.value && currentAppointmentId.value != null) {
      print("EDIT MODE: Redirecting to updateAppointment instead of createAppointment");
      await updateAppointment();
      return;
    }
    
    // Check if we're logged in
    if (_authService.currentUser.value == null) {
      Get.snackbar(
        'Error',
        'You need to be logged in to book an appointment',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
      return;
    }
    
    // Print out user details for debugging
    final user = _authService.currentUser.value;
    print("User details for appointment creation:");
    print("User ID: ${user?.id}");
    print("User role: ${user?.role}");
    print("User client code: ${user?.clientCode}");
    if (user != null) {
      print("Full user data: ${user.toMap()}");
    }
    
    // Try to get client code from multiple sources in order of preference:
    // 1. From the raw login/signup user data (highest priority)
    // 2. From current user object (in memory)
    // 3. From raw API response stored during login/signup
    // 4. From client code stored separately
    // 5. From raw appointments data if available
    // 6. If client, use their own ID
    
    // First, try to get from raw user data (from login/signup)
    String? clientCode = _authService.getClientCodeFromUserData();
    print("Client code from raw user data: $clientCode");
    
    // If not found, try from current user object
    if (clientCode == null || clientCode.isEmpty) {
      clientCode = user?.clientCode;
      print("Client code from current user object: $clientCode");
    }
    
    if (clientCode == null || clientCode.isEmpty) {
      // Try to get from raw API response
      clientCode = _authService.getClientCodeFromRawResponse();
      print("Client code from raw API response: $clientCode");
    }
    
    if (clientCode == null || clientCode.isEmpty) {
      // Try the helper method which checks both user object and local storage
      clientCode = _authService.getClientCode();
      print("Client code from helper method: $clientCode");
    }
    
    if (clientCode == null || clientCode.isEmpty) {
      // Try to get from raw appointments data
      clientCode = repository.appointmentService.getClientCodeFromAppointments();
      print("Client code from raw appointments data: $clientCode");
    }
    
    final String? userId = _authService.getUserId();
    print("User ID from helper method: $userId");
    
    if (clientCode == null || clientCode.isEmpty) {
      // If we're a client, we don't need a client code - use our own ID
      if (_authService.isClient && userId != null) {
        print("User is a client, using their ID as client code: $userId");
        
        // Continue with appointment creation using client's own ID
        if (reasonController.text.isEmpty) {
          Get.snackbar(
            'Error',
            'Please enter a reason for the appointment',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade100,
          );
          return;
        }
        
        isLoading.value = true;
        try {
          print("Creating appointment with client ID: $userId (client creating their own appointment)");
          
          final newAppointment = await repository.createAppointment(
            clientCode: userId,
            date: selectedDate.value,
            time: selectedTime.value ?? '9:00 AM',
            reason: reasonController.text.trim(),
          );
          
          print("Appointment created successfully, fetching updated appointment list...");
          await fetchAppointments(date: selectedDate.value);
          
          // Clear form
          reasonController.clear();
          selectedTime.value = null;
          
          Get.back(); // Close form
          Get.snackbar(
            'Success',
            'Appointment created successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade100,
          );
        } catch (e) {
          print("Error creating appointment: $e");
          _handleError(e, 'Failed to create appointment');
        } finally {
          isLoading.value = false;
        }
        return;
      }
      
      // Check for raw API response as last resort
      final rawResponse = _authService.getRawApiResponse();
      print("Checking raw API response for client info: ${rawResponse != null}");
      
      // If we have a raw response, try to extract client info
      if (rawResponse != null && rawResponse['data'] != null) {
        final data = rawResponse['data'];
        print("Raw API response data available: ${data.keys.join(', ')}");
        
        // Check if this is a client
        if (data['role'] == 'client' && data['_id'] != null) {
          print("User is a client in raw response, using ID: ${data['_id']}");
          clientCode = data['_id'];
        } else if (data['clientCode'] != null) {
          print("Found client code in raw response: ${data['clientCode']}");
          clientCode = data['clientCode'];
        }
      }
      
      // If still no client code, show error
      if (clientCode == null || clientCode.isEmpty) {
        Get.snackbar(
          'Error',
          'Client code not found. Please contact support',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
        );
        return;
      }
    }
    
    if (reasonController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a reason for the appointment',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
      return;
    }
    
    isLoading.value = true;
    try {
      print("Creating appointment with client code: $clientCode");
      
      final newAppointment = await repository.createAppointment(
        clientCode: clientCode,
        date: selectedDate.value,
        time: selectedTime.value ?? '9:00 AM',
        reason: reasonController.text.trim(),
      );
      
      print("Appointment created successfully, fetching updated appointment list...");
      
      // Refresh appointments list from the server
      if (!_authService.isClient) {
        await fetchUserAppointments();
      } else {
        await fetchAppointments(date: selectedDate.value);
      }
      
      // Clear form
      reasonController.clear();
      selectedTime.value = null;
      
      Get.back(); // Close form
      Get.snackbar(
        'Success',
        'Appointment created successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    } catch (e) {
      print("Error creating appointment: $e");
      _handleError(e, 'Failed to create appointment');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Update an existing appointment
  Future<void> updateAppointment() async {
    print("Starting appointment update process");
    
    if (currentAppointmentId.value == null) {
      print("ERROR: No appointment ID provided for update");
      Get.snackbar(
        'Error',
        'No appointment ID provided for update',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
      return;
    }
    
    if (reasonController.text.isEmpty) {
      print("ERROR: Missing reason for appointment update");
      Get.snackbar(
        'Error',
        'Please enter a reason for the appointment',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
      return;
    }
    
    if (selectedTime.value == null) {
      print("ERROR: Missing time for appointment update");
      Get.snackbar(
        'Error',
        'Please select a time for the appointment',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
      return;
    }
    
    isLoading.value = true;
    try {
      print("Updating appointment with ID: ${currentAppointmentId.value}");
      print("Date: ${DateFormat('yyyy-MM-dd').format(selectedDate.value)}");
      print("Time: ${selectedTime.value}");
      print("Reason: ${reasonController.text.trim()}");
      
      // Create a map with the updated values
      final Map<String, dynamic> updateData = {
        'date': DateFormat('yyyy-MM-dd').format(selectedDate.value),
        'time': selectedTime.value,
        'reason': reasonController.text.trim(),
        // Add more fields that might be needed by the API
        'status': 'pending', // Keep the existing status or specify a default
      };
      
      print("Full update data: $updateData");
      
      // Call API to update the appointment
      final updatedAppointment = await repository.updateAppointment(
        appointmentId: currentAppointmentId.value!,
        updateData: updateData,
      );
      
      print("Update successful, appointment data: ${updatedAppointment.toJson()}");
      
      // Refresh the appointments list
      if (_authService.isClient) {
        await fetchAppointments();
      } else {
        await fetchUserAppointments();
      }
      
      // Reset editing state
      isEditing.value = false;
      currentAppointmentId.value = null;
      
      // Clear form
      reasonController.clear();
      selectedTime.value = null;
      
      // Navigate back and show success message
      Get.back();
      Get.snackbar(
        'Success',
        'Appointment updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    } catch (e) {
      print("ERROR updating appointment: $e");
      // Check for permission error
      if (e.toString().toLowerCase().contains('permission') || 
          e.toString().toLowerCase().contains('not allowed') ||
          e.toString().contains('only')) {
        _handleError('You don\'t have permission to update this appointment. Please contact the service provider.', 
                     'Permission Denied');
      } else {
        _handleError(e, 'Failed to update appointment');
      }
    } finally {
      isLoading.value = false;
    }
  }
  
  // Fetch appointments for users
  Future<void> fetchUserAppointments() async {
    isLoading.value = true;
    try {
      print("Starting fetchUserAppointments...");
      
      // We're specifically fetching user appointments regardless of any filters
      print("Making API call to getAppointmentsByUser endpoint");
      final fetchedAppointments = await repository.getAppointmentsByUser();
      
      print("API call successful, received ${fetchedAppointments.length} appointments");
      
      // Save client code from the first appointment if available
      if (fetchedAppointments.isNotEmpty) {
        print("First appointment: ${fetchedAppointments.first.toJson()}");
        
        // Extract and save the client code from the first appointment
        try {
          final firstAppointmentJson = fetchedAppointments.first.toJson();
          final Map<String, dynamic> appointmentData = json.decode(firstAppointmentJson);
          
          // Save to auth service
          _authService.saveClientCodeFromAppointment(appointmentData);
          
          print("Saved client code from appointment data for future use");
        } catch (e) {
          print("Error extracting client code from appointment: $e");
        }
      }
      
      // Update the appointments list
      appointments.value = fetchedAppointments;
      appointments.refresh(); // Ensure UI updates
      
      print("Appointments list updated with ${appointments.length} items");
    } catch (e) {
      print("ERROR in fetchUserAppointments: $e");
      _handleError(e, 'Failed to load appointments');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Update appointment status
  Future<void> updateAppointmentStatus(
    String appointmentId, 
    String status,
    {String? notes, String? prescriptionFile}
  ) async {
    isLoading.value = true;
    try {
      final updatedAppointment = await repository.updateAppointmentStatus(
        appointmentId: appointmentId,
        status: status,
        notes: notes,
        prescriptionFile: prescriptionFile,
      );
      
      // Update in local list
      final index = appointments.indexWhere((a) => a.id == appointmentId);
      if (index != -1) {
        appointments[index] = updatedAppointment;
        appointments.refresh();
      }
      
      Get.back(); // Close dialog
      Get.snackbar(
        'Success',
        'Appointment updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    } catch (e) {
      _handleError(e, 'Failed to update appointment');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Helper to check if user can edit appointments fully - all users can now edit
  bool get canEditAppointments => true;
  
  // Better cancel implementation for regular users
  Future<void> cancelAppointmentForUser(String appointmentId) async {
    isLoading.value = true;
    try {
      print("Regular user cancelling appointment ID: $appointmentId");
      
      final updatedAppointment = await repository.cancelAppointmentForUser(appointmentId);
      
      // Update in local list
      final index = appointments.indexWhere((a) => a.id == appointmentId);
      if (index != -1) {
        appointments[index] = updatedAppointment;
        appointments.refresh();
      }
      
      Get.snackbar(
        'Success',
        'Appointment cancelled successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        duration: Duration(seconds: 3),
      );
    } catch (e) {
      print("Error cancelling appointment for user: $e");
      _handleError(e, 'Failed to cancel appointment');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Delete appointment
  Future<void> deleteAppointment(String appointmentId) async {
    isLoading.value = true;
    try {
      final success = await repository.deleteAppointment(appointmentId);
      
      if (success) {
        // Remove from local list
        appointments.removeWhere((a) => a.id == appointmentId);
        
        Get.back(); // Close dialog
        Get.snackbar(
          'Success',
          'Appointment deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
        );
      }
    } catch (e) {
      _handleError(e, 'Failed to delete appointment');
    } finally {
      isLoading.value = false;
    }
  }
  
  // For client - set appointment limit
  Future<void> setAppointmentLimit(int limit) async {
    if (!_authService.isClient) return;
    
    isLoading.value = true;
    try {
      final success = await repository.setAppointmentLimit(limit);
      
      if (success) {
        Get.back(); // Close dialog
        Get.snackbar(
          'Success',
          'Appointment limit updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
        );
      }
    } catch (e) {
      _handleError(e, 'Failed to update appointment limit');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Helper to handle errors
  void _handleError(dynamic error, String fallbackMessage) {
    final message = error is String ? error : fallbackMessage;
    print('Error: $error');
    
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
    );
  }
  
  // Check if user is a client
  bool get isClient => _authService.isClient;
  
  // Get current user
  UserModel? get currentUser => _authService.currentUser.value;
  
  // Cancel appointment (for users and clients)
  Future<void> cancelAppointment(String appointmentId) async {
    isLoading.value = true;
    try {
      // For regular users, use dedicated method that respects permissions
      if (!_authService.isClient) {
        await cancelAppointmentForUser(appointmentId);
      } else {
        // Clients can use the standard status update
        await updateAppointmentStatus(appointmentId, 'cancelled');
        
        Get.snackbar(
          'Success',
          'Appointment cancelled successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
        );
      }
    } catch (e) {
      _handleError(e, 'Failed to cancel appointment');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Fetch appointments for a specific user (for client role)
  Future<void> fetchAppointmentsForUser(String userId, {DateTime? date, String? status}) async {
    isLoading.value = true;
    try {
      final fetchedAppointments = await repository.getAppointments(
        date: date ?? selectedDate.value,
        status: status ?? selectedStatus.value,
        userId: userId,
      );
      appointments.value = fetchedAppointments;
    } catch (e) {
      _handleError(e, 'Failed to load user appointments');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Fetch all appointments for a specific date (for client)
  Future<void> fetchAllAppointmentsForDate(DateTime date) async {
    isLoading.value = true;
    try {
      final fetchedAppointments = await repository.getAppointments(date: date);
      // Sort by time
      fetchedAppointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      appointments.value = fetchedAppointments;
    } catch (e) {
      _handleError(e, 'Failed to load appointments');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Fetch available slots for the selected date
  Future<void> fetchAvailableSlotsForSelectedDate() async {
    isFetchingSlots.value = true;
    try {
      String? clientId;
      if (_authService.isClient) {
        clientId = _authService.currentUser.value?.id;
      } else {
        // For users, fetch the real clientId by clientCode
        final clientCode = _authService.currentUser.value?.clientCode;
        if (clientCode != null) {
          clientId = await repository.getClientIdByCode(clientCode);
        }
      }
      if (clientId == null) {
        availableSlots.value = [];
        return;
      }
      final slots = await repository.getAvailableSlots(
        clientId: clientId,
        date: selectedDate.value,
      );
      // Filter out past slots for today
      final now = DateTime.now();
      final isToday = selectedDate.value.year == now.year &&
          selectedDate.value.month == now.month &&
          selectedDate.value.day == now.day;
      List<String> filteredSlots = slots;
      if (isToday) {
        filteredSlots = slots.where((slot) {
          // Parse slot time (e.g., '9:00 AM')
          final slotTime = _parseTimeOfDay(slot, selectedDate.value);
          return slotTime.isAfter(now);
        }).toList();
      }
      availableSlots.value = filteredSlots;
    } catch (e) {
      availableSlots.value = [];
    } finally {
      isFetchingSlots.value = false;
    }
  }
  
  // Helper to parse slot string to DateTime
  DateTime _parseTimeOfDay(String slot, DateTime date) {
    final format = DateFormat('h:mm a');
    final time = format.parse(slot);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }
} 