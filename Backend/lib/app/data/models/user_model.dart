import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class User {
  @JsonKey(name: '_id')
  final String? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? role;
  final String? clientCode;
  final String? clientBusinessName;
  final String? logoUrl;
  final String? themeColor;
  final bool? isOnDuty;
  final String? clinicStartTime;
  final int? appointmentDuration;
  final int? appointmentLimit;
  final String? createdAt;
  final String? updatedAt;

  User({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.role,
    this.clientCode,
    this.clientBusinessName,
    this.logoUrl,
    this.themeColor,
    this.isOnDuty,
    this.clinicStartTime,
    this.appointmentDuration,
    this.appointmentLimit,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? clientCode,
    String? clientBusinessName,
    String? logoUrl,
    String? themeColor,
    bool? isOnDuty,
    String? clinicStartTime,
    int? appointmentDuration,
    int? appointmentLimit,
    String? createdAt,
    String? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      clientCode: clientCode ?? this.clientCode,
      clientBusinessName: clientBusinessName ?? this.clientBusinessName,
      logoUrl: logoUrl ?? this.logoUrl,
      themeColor: themeColor ?? this.themeColor,
      isOnDuty: isOnDuty ?? this.isOnDuty,
      clinicStartTime: clinicStartTime ?? this.clinicStartTime,
      appointmentDuration: appointmentDuration ?? this.appointmentDuration,
      appointmentLimit: appointmentLimit ?? this.appointmentLimit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
} 