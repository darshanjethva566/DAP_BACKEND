import 'dart:convert';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? clientCode;
  final String? clientBusinessName;
  final String? logoUrl;
  final String? themeColor;
  final int? appointmentLimit;
  final bool? isOnDuty;
  final int? appointmentDuration;
  final String? businessStartTime;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.clientCode,
    this.clientBusinessName,
    this.logoUrl,
    this.themeColor,
    this.appointmentLimit,
    this.isOnDuty,
    this.appointmentDuration,
    this.businessStartTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'clientCode': clientCode,
      'clientBusinessName': clientBusinessName,
      'logoUrl': logoUrl,
      'themeColor': themeColor,
      'appointmentLimit': appointmentLimit,
      'isOnDuty': isOnDuty,
      'appointmentDuration': appointmentDuration,
      'businessStartTime': businessStartTime,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    // Print debug info about the map we're parsing
    print("DEBUG USER MODEL: Creating model from map: ${json.encode(map)}");
    
    return UserModel(
      id: map['_id'] ?? map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      role: map['role'] ?? 'user', // Default role is 'user'
      clientCode: map['clientCode'],
      clientBusinessName: map['clientBusinessName'] ?? map['business']?['businessName'],
      logoUrl: map['logoUrl'] ?? map['business']?['logoUrl'],
      themeColor: map['themeColor'] ?? map['business']?['themeColor'],
      appointmentLimit: map['appointmentLimit']?.toInt() ?? map['business']?['appointmentLimit']?.toInt() ?? 10,
      isOnDuty: map['isOnDuty'] ?? false,
      appointmentDuration: map['appointmentDuration']?.toInt() ?? map['business']?['appointmentDuration']?.toInt() ?? 30,
      businessStartTime: map['businessStartTime'],
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) => UserModel.fromMap(json.decode(source));

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? clientCode,
    String? clientBusinessName,
    String? logoUrl,
    String? themeColor,
    int? appointmentLimit,
    bool? isOnDuty,
    int? appointmentDuration,
    String? businessStartTime,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      clientCode: clientCode ?? this.clientCode,
      clientBusinessName: clientBusinessName ?? this.clientBusinessName,
      logoUrl: logoUrl ?? this.logoUrl,
      themeColor: themeColor ?? this.themeColor,
      appointmentLimit: appointmentLimit ?? this.appointmentLimit,
      isOnDuty: isOnDuty ?? this.isOnDuty,
      appointmentDuration: appointmentDuration ?? this.appointmentDuration,
      businessStartTime: businessStartTime ?? this.businessStartTime,
    );
  }
  
  // Convenience getters
  bool get isClient => role == 'client';
  bool get isUser => role == 'user';
} 