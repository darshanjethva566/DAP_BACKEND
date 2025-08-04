import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'appointment_model.g.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  completed,
  cancelled
}

@JsonSerializable()
class Appointment {
  @JsonKey(name: '_id')
  final String? id;
  
  @JsonKey(name: 'clientId')
  final String? clientId;
  
  @JsonKey(name: 'userId')
  final String? userId;
  
  @JsonKey(includeIfNull: false)
  final User? client;
  
  @JsonKey(includeIfNull: false)
  final User? user;
  
  final String? status;
  final String? date;
  final String? time;
  final String? reason;
  final String? notes;
  final int? appointmentNumber;
  final String? estimatedTime;
  final String? prescriptionUrl;
  final String? createdAt;
  final String? updatedAt;

  Appointment({
    this.id,
    this.clientId,
    this.userId,
    this.client,
    this.user,
    this.status,
    this.date,
    this.time,
    this.reason,
    this.notes,
    this.appointmentNumber,
    this.estimatedTime,
    this.prescriptionUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) => _$AppointmentFromJson(json);
  
  Map<String, dynamic> toJson() => _$AppointmentToJson(this);

  Appointment copyWith({
    String? id,
    String? clientId,
    String? userId,
    User? client,
    User? user,
    String? status,
    String? date,
    String? time,
    String? reason,
    String? notes,
    int? appointmentNumber,
    String? estimatedTime,
    String? prescriptionUrl,
    String? createdAt,
    String? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      userId: userId ?? this.userId,
      client: client ?? this.client,
      user: user ?? this.user,
      status: status ?? this.status,
      date: date ?? this.date,
      time: time ?? this.time,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      appointmentNumber: appointmentNumber ?? this.appointmentNumber,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      prescriptionUrl: prescriptionUrl ?? this.prescriptionUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AppointmentModel {
  final String id;
  final String userId;
  final String providerId;
  final String userName;
  final String userPhone;
  final String providerName;
  final String serviceName;
  final DateTime date;
  final int duration;
  final double price;
  final AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  AppointmentModel({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.userName,
    required this.userPhone,
    required this.providerName,
    required this.serviceName,
    required this.date,
    required this.duration,
    required this.price,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'providerId': providerId,
      'userName': userName,
      'userPhone': userPhone,
      'providerName': providerName,
      'serviceName': serviceName,
      'date': Timestamp.fromDate(date),
      'duration': duration,
      'price': price,
      'status': status.toString().split('.').last,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    AppointmentStatus getStatus(String statusStr) {
      switch (statusStr) {
        case 'pending':
          return AppointmentStatus.pending;
        case 'confirmed':
          return AppointmentStatus.confirmed;
        case 'completed':
          return AppointmentStatus.completed;
        case 'cancelled':
          return AppointmentStatus.cancelled;
        default:
          return AppointmentStatus.pending;
      }
    }

    return AppointmentModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      providerId: map['providerId'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? '',
      providerName: map['providerName'] ?? '',
      serviceName: map['serviceName'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      duration: map['duration']?.toInt() ?? 30,
      price: (map['price'] ?? 0).toDouble(),
      status: getStatus(map['status'] ?? 'pending'),
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create a copy of the appointment with different values
  AppointmentModel copyWith({
    String? id,
    String? userId,
    String? providerId,
    String? userName,
    String? userPhone,
    String? providerName,
    String? serviceName,
    DateTime? date,
    int? duration,
    double? price,
    AppointmentStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      providerId: providerId ?? this.providerId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      providerName: providerName ?? this.providerName,
      serviceName: serviceName ?? this.serviceName,
      date: date ?? this.date,
      duration: duration ?? this.duration,
      price: price ?? this.price,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
} 