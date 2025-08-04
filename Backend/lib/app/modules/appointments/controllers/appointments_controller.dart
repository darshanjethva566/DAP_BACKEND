import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/repositories/appointment_repository.dart';
import 'package:das_app/app/data/repositories/auth_repository.dart';
import 'package:das_app/app/core/utils/logger.dart';
import 'package:das_app/app/data/repositories/appointments_repository.dart';
import 'package:das_app/app/data/services/auth_service.dart';

class AppointmentsController extends GetxController {
  final AppointmentsRepository repository;
  final AuthService _authService = Get.find<AuthService>();
  
  AppointmentsController({required this.repository});
  
  // Current user
  final Rx<User?> currentUser = Rx<User?>(null);
  
  // Appointments list
  final RxList<Appointment> appointments = <Appointment>[].obs;
  
  // Filter options
  final selectedFilter = 'all'.obs;
  final filterOptions = ['all', 'pending', 'confirmed', 'completed', 'cancelled'];
  
  // Loading state
  final isLoading = false.obs;
  
  // Selected date
  final selectedDate = DateTime.now().obs;
  
  @override
  void onInit() {
    super.onInit();
    getCurrentUser();
  }
  
  // Get current user
  Future<void> getCurrentUser() async {
    final user = await _authService.getCurrentUser();
    currentUser.value = user;
    fetchAppointments();
  }
  
  // Fetch appointments
  Future<void> fetchAppointments() async {
    try {
      isLoading.value = true;
      
      if (currentUser.value?.role == 'client') {
        // Fetch appointments for the client (service provider)
        appointments.value = await repository.getAppointmentsByProvider(currentUser.value!.id);
      } else {
        // Fetch appointments for the regular user
        appointments.value = await repository.getAppointmentsByUser(currentUser.value!.id);
      }
      
      // Sort appointments by date (newest first)
      appointments.sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      LoggerUtil.error('Fetch appointments error: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Filter appointments by status
  List<Appointment> get filteredAppointments {
    if (selectedFilter.value == 'all') {
      return appointments;
    }
    
    return appointments.where((appointment) => 
      appointment.status == selectedFilter.value).toList();
  }
  
  // Filter appointments by date
  List<Appointment> get appointmentsByDate {
    if (selectedFilter.value == 'all') {
      return appointments.where((a) => 
        isSameDay(a.date, selectedDate.value)
      ).toList();
    } else {
      return appointments.where((a) => 
        isSameDay(a.date, selectedDate.value) && 
        a.status.toString().toLowerCase().contains(selectedFilter.value)
      ).toList();
    }
  }
  
  // Filter appointments by status
  List<Appointment> get appointmentsByStatus {
    if (selectedFilter.value == 'all') {
      return appointments;
    } else {
      return appointments.where((a) => 
        a.status.toString().toLowerCase().contains(selectedFilter.value)
      ).toList();
    }
  }
  
  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  // Change filter
  void changeFilter(String filter) {
    selectedFilter.value = filter;
  }
  
  // Change date
  void changeDate(DateTime date) {
    selectedDate.value = date;
  }
  
  // Update appointment status
  Future<void> updateAppointmentStatus(String id, String status) async {
    try {
      isLoading.value = true;
      await repository.updateAppointmentStatus(id, status);
      await fetchAppointments(); // Refresh the list
      Get.snackbar('Success', 'Appointment status updated');
    } catch (e) {
      LoggerUtil.error('Update appointment status error: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Delete appointment
  Future<void> deleteAppointment(String id) async {
    try {
      isLoading.value = true;
      await repository.deleteAppointment(id);
      appointments.removeWhere((appointment) => appointment.id == id);
      Get.snackbar('Success', 'Appointment deleted');
    } catch (e) {
      LoggerUtil.error('Delete appointment error: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Format date
  String formatDate(String? dateStr) {
    if (dateStr == null) return '';
    
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEE, MMM d, yyyy').format(date);
    } catch (e) {
      LoggerUtil.error('Format date error: $e');
      return dateStr;
    }
  }
  
  // Check if user is client
  bool get isClient => currentUser.value?.role == 'client';
  
  // Check if client is on duty
  bool get isOnDuty => currentUser.value?.isOnDuty ?? false;
} 