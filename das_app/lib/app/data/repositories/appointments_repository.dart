import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/data/services/appointment_service.dart';
import 'package:get/get.dart';

class AppointmentsRepository {
  final AppointmentService _service = Get.find<AppointmentService>();
  
  // Add getter for appointment service
  AppointmentService get appointmentService => _service;
  
  Future<List<AppointmentModel>> getAppointments({String? status, DateTime? date, String? userId}) async {
    return await _service.getAppointments(status: status, date: date, userId: userId);
  }
  
  Future<List<AppointmentModel>> getAppointmentsByUser() async {
    return await _service.getAppointmentsByUser();
  }
  
  Future<AppointmentModel> createAppointment({
    required String clientCode,
    required DateTime date,
    required String time,
    required String reason,
    String? prescriptionUrl,
  }) async {
    return await _service.createAppointment(
      clientCode: clientCode,
      date: date,
      time: time,
      reason: reason,
      prescriptionUrl: prescriptionUrl,
    );
  }
  
  Future<AppointmentModel> updateAppointment({
    required String appointmentId,
    required Map<String, dynamic> updateData,
  }) async {
    return await _service.updateAppointment(
      appointmentId: appointmentId,
      updateData: updateData,
    );
  }
  
  Future<AppointmentModel> updateAppointmentStatus({
    required String appointmentId,
    required String status,
    String? notes,
    String? prescriptionFile,
  }) async {
    return await _service.updateAppointmentStatus(
      appointmentId: appointmentId,
      status: status,
      notes: notes,
      prescriptionFile: prescriptionFile,
    );
  }
  
  Future<bool> deleteAppointment(String appointmentId) async {
    return await _service.deleteAppointment(appointmentId);
  }
  
  Future<bool> setAppointmentLimit(int limit) async {
    return await _service.setAppointmentLimit(limit);
  }
  
  // Allow regular users to cancel appointments (respecting backend permissions)
  Future<AppointmentModel> cancelAppointmentForUser(String appointmentId) async {
    return await appointmentService.cancelAppointmentForUser(appointmentId);
  }
  
  Future<List<String>> getAvailableSlots({required String clientId, required DateTime date}) async {
    return await _service.getAvailableSlots(clientId: clientId, date: date);
  }
  
  Future<String?> getClientIdByCode(String clientCode) async {
    return await _service.getClientIdByCode(clientCode);
  }
} 