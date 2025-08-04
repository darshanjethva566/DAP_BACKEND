import 'dart:io';
import 'package:dio/dio.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/providers/api/api_client.dart';
import 'package:das_app/app/data/providers/api/dio_client.dart';
import 'package:das_app/app/core/utils/logger.dart';

class AppointmentRepository {
  final ApiClient _apiClient = ApiClient(DioClient.dio);
  
  // Create appointment
  Future<Appointment?> createAppointment({
    required String clientId,
    required String date,
    required String time,
    required String reason,
    File? file,
  }) async {
    try {
      final data = {
        'clientId': clientId,
        'date': date,
        'time': time,
        'reason': reason,
      };
      
      final response = await _apiClient.createAppointment(data, file: file);
      
      if (response.isSuccess && response.hasData) {
        return response.data;
      }
      
      return null;
    } on DioException catch (e) {
      LoggerUtil.error('Create appointment DioError: ${e.message}');
      return null;
    } catch (e) {
      LoggerUtil.error('Create appointment error: $e');
      return null;
    }
  }
  
  // Get appointments for doctor
  Future<List<Appointment>?> getDoctorAppointments() async {
    try {
      final response = await _apiClient.getDoctorAppointments();
      
      if (response.isSuccess && response.hasData) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      LoggerUtil.error('Get doctor appointments error: $e');
      return null;
    }
  }
  
  // Get appointments for patient
  Future<List<Appointment>?> getPatientAppointments() async {
    try {
      final response = await _apiClient.getPatientAppointments();
      
      if (response.isSuccess && response.hasData) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      LoggerUtil.error('Get patient appointments error: $e');
      return null;
    }
  }
  
  // Update appointment status
  Future<Appointment?> updateAppointmentStatus(String id, String status) async {
    try {
      final response = await _apiClient.updateAppointmentStatus(id, {
        'status': status,
      });
      
      if (response.isSuccess && response.hasData) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      LoggerUtil.error('Update appointment status error: $e');
      return null;
    }
  }
  
  // Delete appointment
  Future<bool> deleteAppointment(String id) async {
    try {
      final response = await _apiClient.deleteAppointment(id);
      
      return response.isSuccess;
    } catch (e) {
      LoggerUtil.error('Delete appointment error: $e');
      return false;
    }
  }
  
  // Set appointment limit
  Future<User?> setAppointmentLimit(int limit) async {
    try {
      final response = await _apiClient.setAppointmentLimit({
        'appointmentLimit': limit,
      });
      
      if (response.isSuccess && response.hasData) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      LoggerUtil.error('Set appointment limit error: $e');
      return null;
    }
  }
} 