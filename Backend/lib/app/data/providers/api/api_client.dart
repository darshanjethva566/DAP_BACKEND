import 'dart:io';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:das_app/app/data/models/api_response_model.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/models/appointment_model.dart';
import 'package:das_app/app/data/models/prescription_model.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // Auth Endpoints
  @POST('/auth/login')
  Future<ApiResponse<User>> login(@Body() Map<String, dynamic> data);

  @POST('/auth/register')
  @MultiPart()
  Future<ApiResponse<User>> register(@Part() Map<String, dynamic> data, {@Part() File? logo});

  @PATCH('/auth/toggle-duty')
  Future<ApiResponse<User>> toggleDutyStatus(@Body() Map<String, dynamic> data);

  // Appointment Endpoints
  @POST('/appointments/create')
  @MultiPart()
  Future<ApiResponse<Appointment>> createAppointment(@Part() Map<String, dynamic> data, {@Part() File? file});

  @GET('/appointments/doctor')
  Future<ApiResponse<List<Appointment>>> getDoctorAppointments();

  @GET('/appointments/patient')
  Future<ApiResponse<List<Appointment>>> getPatientAppointments();

  @PUT('/appointments/update/{id}')
  Future<ApiResponse<Appointment>> updateAppointmentStatus(@Path('id') String id, @Body() Map<String, dynamic> data);

  @DELETE('/appointments/{id}')
  Future<ApiResponse<dynamic>> deleteAppointment(@Path('id') String id);

  @PATCH('/appointments/set-limit')
  Future<ApiResponse<User>> setAppointmentLimit(@Body() Map<String, dynamic> data);

  // Prescription Endpoints
  @POST('/prescriptions/add')
  @MultiPart()
  Future<ApiResponse<Prescription>> addPrescription(
    @Part() Map<String, dynamic> data,
    {@Part() File? file}
  );

  @GET('/prescriptions/{appointmentId}')
  Future<ApiResponse<Prescription>> getPrescription(@Path('appointmentId') String appointmentId);
} 