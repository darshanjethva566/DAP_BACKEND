import 'package:get/get.dart';
import 'package:das_app/app/core/utils/api_service.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:dio/dio.dart' as dio;
import 'package:get/get_connect/http/src/multipart/form_data.dart';
import 'package:get/get_connect/http/src/multipart/multipart_file.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:get_storage/get_storage.dart';

class AppointmentService {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();
  final GetStorage _storage = GetStorage();

  // Create a new appointment for a user
  Future<AppointmentModel> createAppointment({
    required String clientCode,
    required DateTime date,
    required String time,
    required String reason,
    String? prescriptionUrl,
  }) async {
    try {
      // Try both 'clientCode' and 'clientId' to see which one works
      final Map<String, dynamic> formData = {
        'clientCode': clientCode,
        'clientId': clientCode, // Add clientId field with the same value
        'date': DateFormat('yyyy-MM-dd').format(date),
        'time': time,
        'reason': reason,
      };

      if (prescriptionUrl != null) {
        // Will be handled separately if needed
      }

      print("Sending appointment creation request with data: $formData");

      final response = await _apiService.post(
        'appointments/create',
        formData,
      );

      // Access the data property from the response
      final responseData = response is dio.Response ? response.data : response;
      
      if (responseData['status'] == true) {
        return AppointmentModel.fromMap(responseData['data']);
      } else {
        throw responseData['message'] ?? 'Failed to create appointment';
      }
    } catch (e) {
      print("Appointment creation error: $e");
      rethrow;
    }
  }

  // Get appointments based on user role
  Future<List<AppointmentModel>> getAppointments({
    String? status,
    DateTime? date,
    String? userId,
  }) async {
    try {
      final endpoint = _authService.isClient 
          ? 'appointments/client' 
          : 'appointments/user';
          
      String url = endpoint;
      List<String> queryParams = [];
      
      if (status != null) queryParams.add('status=$status');
      if (date != null) queryParams.add('date=${DateFormat('yyyy-MM-dd').format(date)}');
      if (_authService.isClient && userId != null) queryParams.add('userId=$userId');
      
      if (queryParams.isNotEmpty) {
        url += '?' + queryParams.join('&');
      }

      final response = await _apiService.get(url);
      
      // Access the data property from the response
      final responseData = response is dio.Response ? response.data : response;

      if (responseData['status'] == true) {
        final List<dynamic> appointmentsData = responseData['data'] ?? [];
        return appointmentsData
            .map((data) => AppointmentModel.fromMap(data))
            .toList();
      } else {
        throw responseData['message'] ?? 'Failed to load appointments';
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get appointments for the current user
  Future<List<AppointmentModel>> getAppointmentsByUser() async {
    try {
      final response = await _apiService.get('appointments/user');
      
      // Access the data property from the response
      final responseData = response is dio.Response ? response.data : response;

      if (responseData['status'] == true) {
        final List<dynamic> appointmentsData = responseData['data'] ?? [];
        
        // Save the raw appointments data for future reference
        try {
          if (appointmentsData.isNotEmpty) {
            print("Saving raw appointments data to local storage");
            _storage.write('raw_appointments_data', json.encode(appointmentsData));
            
            // First save the raw appointment data for client code extraction
            final firstAppointment = appointmentsData.first;
            // Save client code from the first appointment
            _authService.saveClientCodeFromAppointment(firstAppointment);
          }
        } catch (e) {
          print("Error saving raw appointments data: $e");
        }
        
        return appointmentsData
            .map((data) => AppointmentModel.fromMap(data))
            .toList();
      } else {
        throw responseData['message'] ?? 'Failed to load appointments';
      }
    } catch (e) {
      rethrow;
    }
  }

  // Update appointment status
  Future<AppointmentModel> updateAppointmentStatus({
    required String appointmentId,
    required String status,
    String? notes,
    String? prescriptionFile,
  }) async {
    try {
      final Map<String, dynamic> payload = {
        'status': status,
      };
      
      if (notes != null) payload['notes'] = notes;
      
      if (prescriptionFile != null) {
        // Special handling for files would go here
      }

      final response = await _apiService.put(
        'appointments/update/$appointmentId',
        payload,
      );
      
      // Access the data property from the response
      final responseData = response is dio.Response ? response.data : response;

      if (responseData['status'] == true) {
        return AppointmentModel.fromMap(responseData['data']);
      } else {
        throw responseData['message'] ?? 'Failed to update appointment';
      }
    } catch (e) {
      rethrow;
    }
  }

  // Delete an appointment
  Future<bool> deleteAppointment(String appointmentId) async {
    try {
      final response = await _apiService.delete('appointments/$appointmentId');
      
      // Access the data property from the response
      final responseData = response is dio.Response ? response.data : response;
      
      if (responseData['status'] == true) {
        return true;
      } else {
        throw responseData['message'] ?? 'Failed to delete appointment';
      }
    } catch (e) {
      rethrow;
    }
  }

  // Set appointment limit for clients
  Future<bool> setAppointmentLimit(int limit) async {
    try {
      if (!_authService.isClient) {
        throw 'Only clients can set appointment limits';
      }
      
      final response = await _apiService.post(
        'appointments/set-limit',
        {'limit': limit},
      );
      
      // Access the data property from the response
      final responseData = response is dio.Response ? response.data : response;
      
      if (responseData['status'] == true) {
        return true;
      } else {
        throw responseData['message'] ?? 'Failed to set appointment limit';
      }
    } catch (e) {
      rethrow;
    }
  }

  // Add method to get raw appointments data
  List<dynamic>? getRawAppointmentsData() {
    try {
      final jsonString = _storage.read('raw_appointments_data');
      if (jsonString != null) {
        return json.decode(jsonString);
      }
    } catch (e) {
      print("Error retrieving raw appointments data: $e");
    }
    return null;
  }
  
  // Get client code from raw appointments data
  String? getClientCodeFromAppointments() {
    try {
      final appointmentsData = getRawAppointmentsData();
      if (appointmentsData != null && appointmentsData.isNotEmpty) {
        final firstAppointment = appointmentsData.first;
        if (firstAppointment['clientId'] != null) {
          if (firstAppointment['clientId'] is Map) {
            final clientIdMap = firstAppointment['clientId'];
            return clientIdMap['_id'] ?? clientIdMap['id'];
          } else {
            return firstAppointment['clientId'].toString();
          }
        }
      }
    } catch (e) {
      print("Error getting client code from appointments: $e");
    }
    return null;
  }

  // Update an existing appointment
  Future<AppointmentModel> updateAppointment({
    required String appointmentId,
    required Map<String, dynamic> updateData,
  }) async {
    try {
      print("Sending appointment update request for ID: $appointmentId");
      print("Update data: $updateData");

      // Add the appointment ID to the update data for API clarity
      final Map<String, dynamic> payload = {
        ...updateData,
        'appointmentId': appointmentId,
      };

      // Try both endpoint formats and HTTP methods to see which one works with the API
      try {
        // First try PUT to appointments/{id}
        String endpoint = 'appointments/$appointmentId';
        print("Trying PUT to endpoint: $endpoint");
        
        final response = await _apiService.put(endpoint, payload);
        
        // Access the data property from the response
        final responseData = response is dio.Response ? response.data : response;
        
        if (responseData['status'] == true) {
          print("Update successful with PUT to endpoint: $endpoint");
          return AppointmentModel.fromMap(responseData['data']);
        } else {
          print("Update failed with PUT to endpoint: $endpoint, trying alternative...");
          throw responseData['message'] ?? 'Failed to update appointment';
        }
      } catch (firstError) {
        // If the first attempt fails, try PUT to the alternative endpoint format
        try {
          String endpoint = 'appointments/update/$appointmentId';
          print("Trying PUT to alternative endpoint: $endpoint");
          
          final response = await _apiService.put(endpoint, payload);
          
          // Access the data property from the response
          final responseData = response is dio.Response ? response.data : response;
          
          if (responseData['status'] == true) {
            print("Update successful with PUT to alternative endpoint: $endpoint");
            return AppointmentModel.fromMap(responseData['data']);
          } else {
            print("Update failed with PUT to alternative endpoint: $endpoint");
            throw responseData['message'] ?? 'Failed to update appointment';
          }
        } catch (secondError) {
          // If PUT requests fail, try POST as a last resort
          try {
            String endpoint = 'appointments/update/$appointmentId';
            print("Trying POST to endpoint: $endpoint");
            
            final response = await _apiService.post(endpoint, payload);
            
            // Access the data property from the response
            final responseData = response is dio.Response ? response.data : response;
            
            if (responseData['status'] == true) {
              print("Update successful with POST to endpoint: $endpoint");
              return AppointmentModel.fromMap(responseData['data']);
            } else {
              print("All update attempts failed");
              throw responseData['message'] ?? 'Failed to update appointment';
            }
          } catch (thirdError) {
            print("All update attempts failed:");
            print("First error (PUT to appointments/{id}): $firstError");
            print("Second error (PUT to appointments/update/{id}): $secondError");
            print("Third error (POST to appointments/update/{id}): $thirdError");
            throw "Failed to update appointment after trying multiple methods";
          }
        }
      }
    } catch (e) {
      print("Appointment update error: $e");
      rethrow;
    }
  }

  // Cancel an appointment (specifically for regular users)
  Future<AppointmentModel> cancelAppointmentForUser(String appointmentId) async {
    try {
      print("Sending user-specific appointment cancellation request for ID: $appointmentId");

      // For regular users, we can only update the status to cancelled
      final Map<String, dynamic> payload = {
        'status': 'cancelled',
      };

      // The endpoint for cancellation is different from update
      String endpoint = 'appointments/update/$appointmentId';
      print("Sending cancellation request to endpoint: $endpoint");
      
      final response = await _apiService.put(endpoint, payload);
      
      // Access the data property from the response
      final responseData = response is dio.Response ? response.data : response;
      
      if (responseData['status'] == true) {
        print("Cancellation successful");
        return AppointmentModel.fromMap(responseData['data']);
      } else {
        print("Cancellation failed with message: ${responseData['message']}");
        throw responseData['message'] ?? 'Failed to cancel appointment';
      }
    } catch (e) {
      print("Appointment cancellation error: $e");
      rethrow;
    }
  }

  // Fetch available slots for a client and date
  Future<List<String>> getAvailableSlots({required String clientId, required DateTime date}) async {
    try {
      final formattedDate = DateFormat('yyyy-MM-dd').format(date);
      final response = await _apiService.get('appointments/available-slots?clientId=$clientId&date=$formattedDate');
      final responseData = response is dio.Response ? response.data : response;
      if (responseData['status'] == true && responseData['data'] != null) {
        return List<String>.from(responseData['data']);
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching available slots: $e');
      return [];
    }
  }

  // Fetch client ObjectId by clientCode
  Future<String?> getClientIdByCode(String clientCode) async {
    try {
      final response = await _apiService.get('auth/client-by-code/$clientCode');
      final responseData = response is dio.Response ? response.data : response;
      if (responseData['status'] == true && responseData['data'] != null) {
        return responseData['data']['_id'] as String?;
      }
      return null;
    } catch (e) {
      print('Error fetching clientId by code: $e');
      return null;
    }
  }
} 