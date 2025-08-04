import 'dart:convert';

import 'package:das_app/app/data/models/user_model.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  completed,
  cancelled,
  noShow,
}

class AppointmentModel {
  final String id;
  final String title;
  final DateTime dateTime;
  final int durationMinutes;
  final AppointmentStatus status;
  final String? notes;
  final String clientId;
  final String userId;
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final String serviceId;
  final String? serviceName;
  final String? reason;
  final double? servicePrice;
  final String? prescriptionId;
  final bool isPaid;
  final DateTime createdAt;
  final DateTime? updatedAt;

  AppointmentModel({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.durationMinutes,
    required this.status,
    this.notes,
    required this.clientId,
    required this.userId,
    this.userName,
    this.userEmail,
    this.userPhone,
    required this.serviceId,
    this.serviceName,
    this.reason,
    this.servicePrice,
    this.prescriptionId,
    this.isPaid = false,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'status': status.toString().split('.').last,
      'notes': notes,
      'clientId': clientId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userPhone': userPhone,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'reason': reason,
      'servicePrice': servicePrice,
      'prescriptionId': prescriptionId,
      'isPaid': isPaid,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    print('Parsing appointment data: ${map.keys.join(', ')}');
    
    // Handle clientId which could be an object or a string
    String clientId;
    if (map['clientId'] is Map) {
      print('clientId type: _Map<String, dynamic>');
      clientId = (map['clientId'] as Map<String, dynamic>)['_id']?.toString() ?? '';
      print('Got clientId as Map, extracted ID: $clientId');
    } else {
      clientId = map['clientId']?.toString() ?? '';
    }
    
    // Handle userId which could be an object or a string
    String userId;
    if (map['userId'] is Map) {
      userId = (map['userId'] as Map<String, dynamic>)['_id']?.toString() ?? '';
    } else {
      userId = map['userId']?.toString() ?? '';
    }
    
    // Parse appointment status
    AppointmentStatus parseStatus(String statusStr) {
      switch (statusStr.toLowerCase()) {
        case 'confirmed':
          return AppointmentStatus.confirmed;
        case 'completed':
          return AppointmentStatus.completed;
        case 'cancelled':
          return AppointmentStatus.cancelled;
        case 'noshow':
        case 'no_show':
        case 'no-show':
          return AppointmentStatus.noShow;
        default:
          return AppointmentStatus.pending;
      }
    }
    
    // Parse dateTime from separate date and time fields
    DateTime parseDateTime() {
      try {
        // If we have separate date and time fields
        if (map['date'] != null && map['time'] != null) {
          final dateStr = map['date'].toString();
          final timeStr = map['time'].toString();
          
          // Parse the date
          DateTime date;
          if (dateStr.contains('T')) {
            date = DateTime.parse(dateStr);
          } else {
            // Handle simple date format
            date = DateTime.parse(dateStr);
          }
          
          // Convert time string (e.g. "9:30 AM") to hours/minutes
          final timeParts = timeStr.split(' ');
          final hourMinute = timeParts[0].split(':');
          int hour = int.parse(hourMinute[0]);
          int minute = int.parse(hourMinute[1]);
          
          // Handle AM/PM
          if (timeParts.length > 1 && timeParts[1].toUpperCase() == 'PM' && hour < 12) {
            hour += 12;
          }
          
          return DateTime(
            date.year, 
            date.month, 
            date.day, 
            hour, 
            minute
          );
        }
        
        // Fallback to now
        return DateTime.now();
      } catch (e) {
        print("Error parsing appointment date/time: $e");
        return DateTime.now();
      }
    }
    
    return AppointmentModel(
      id: map['_id'] ?? '',
      title: map['title'] ?? map['reason'] ?? 'Appointment',
      dateTime: parseDateTime(),
      durationMinutes: int.tryParse(map['durationMinutes']?.toString() ?? '30') ?? 30,
      status: parseStatus(map['status'] ?? 'pending'),
      notes: map['notes'],
      clientId: clientId,
      userId: userId,
      userName: map['userName'] ?? (map['user'] is Map ? map['user']['name'] : null),
      userEmail: map['userEmail'] ?? (map['user'] is Map ? map['user']['email'] : null),
      userPhone: map['userPhone'] ?? (map['user'] is Map ? map['user']['phone'] : null),
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? map['reason'] ?? 'Consultation',
      servicePrice: map['servicePrice']?.toDouble(),
      prescriptionId: map['prescriptionId'] ?? map['prescriptionUrl'],
      isPaid: map['isPaid'] ?? false,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
      reason: map['reason'],
    );
  }

  String toJson() => json.encode(toMap());

  // Enhanced version of toMap that preserves the raw clientId value
  Map<String, dynamic> toRawMap() {
    final Map<String, dynamic> map = toMap();
    // Add additional fields or raw data here if needed
    return map;
  }
  
  // Enhanced version of toJson that includes raw clientId data
  String toDetailedJson() {
    return json.encode(toRawMap());
  }

  factory AppointmentModel.fromJson(String source) => AppointmentModel.fromMap(json.decode(source));

  AppointmentModel copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    int? durationMinutes,
    AppointmentStatus? status,
    String? notes,
    String? clientId,
    String? userId,
    String? userName,
    String? userEmail,
    String? userPhone,
    String? serviceId,
    String? serviceName,
    String? reason,
    double? servicePrice,
    String? prescriptionId,
    bool? isPaid,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      clientId: clientId ?? this.clientId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      servicePrice: servicePrice ?? this.servicePrice,
      prescriptionId: prescriptionId ?? this.prescriptionId,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reason: reason ?? this.reason,
    );
  }

  // Getters for appointment state
  bool get isPending => status == AppointmentStatus.pending;
  bool get isConfirmed => status == AppointmentStatus.confirmed;
  bool get isCompleted => status == AppointmentStatus.completed;
  bool get isCancelled => status == AppointmentStatus.cancelled;
  bool get isNoShow => status == AppointmentStatus.noShow;
  bool get isUpcoming => isPending || isConfirmed;
  bool get isPast => isCompleted || isCancelled || isNoShow;
  bool get hasPrescription => prescriptionId != null && prescriptionId!.isNotEmpty;
} 