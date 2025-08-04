import 'dart:io';
import 'package:dio/dio.dart';
import 'package:das_app/app/data/models/prescription_model.dart';
import 'package:das_app/app/data/providers/api/api_client.dart';
import 'package:das_app/app/data/providers/api/dio_client.dart';
import 'package:das_app/app/core/utils/logger.dart';

class PrescriptionRepository {
  final ApiClient _apiClient = ApiClient(DioClient.dio);
  
  // Add prescription
  Future<Prescription?> addPrescription({
    required String appointmentId,
    required String notes,
    File? file,
  }) async {
    try {
      final data = {
        'appointmentId': appointmentId,
        'notes': notes,
      };
      
      final response = await _apiClient.addPrescription(data, file: file);
      
      if (response.isSuccess && response.hasData) {
        return response.data;
      }
      
      return null;
    } on DioException catch (e) {
      LoggerUtil.error('Add prescription DioError: ${e.message}');
      return null;
    } catch (e) {
      LoggerUtil.error('Add prescription error: $e');
      return null;
    }
  }
  
  // Get prescription
  Future<Prescription?> getPrescription(String appointmentId) async {
    try {
      final response = await _apiClient.getPrescription(appointmentId);
      
      if (response.isSuccess && response.hasData) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      LoggerUtil.error('Get prescription error: $e');
      return null;
    }
  }
} 