import 'dart:convert';

class PrescriptionModel {
  final String id;
  final String appointmentId;
  final String clientId;
  final String userId;
  final String diagnosis;
  final List<Medicine> medicines;
  final String? advice;
  final String? followUpDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  PrescriptionModel({
    required this.id,
    required this.appointmentId,
    required this.clientId,
    required this.userId,
    required this.diagnosis,
    required this.medicines,
    this.advice,
    this.followUpDate,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'appointmentId': appointmentId,
      'clientId': clientId,
      'userId': userId,
      'diagnosis': diagnosis,
      'medicines': medicines.map((x) => x.toMap()).toList(),
      'advice': advice,
      'followUpDate': followUpDate,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory PrescriptionModel.fromMap(Map<String, dynamic> map) {
    return PrescriptionModel(
      id: map['id'] ?? map['_id'] ?? '',
      appointmentId: map['appointmentId'] ?? '',
      clientId: map['clientId'] ?? '',
      userId: map['userId'] ?? '',
      diagnosis: map['diagnosis'] ?? '',
      medicines: List<Medicine>.from(map['medicines']?.map((x) => Medicine.fromMap(x)) ?? []),
      advice: map['advice'],
      followUpDate: map['followUpDate'],
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory PrescriptionModel.fromJson(String source) => PrescriptionModel.fromMap(json.decode(source));

  PrescriptionModel copyWith({
    String? id,
    String? appointmentId,
    String? clientId,
    String? userId,
    String? diagnosis,
    List<Medicine>? medicines,
    String? advice,
    String? followUpDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PrescriptionModel(
      id: id ?? this.id,
      appointmentId: appointmentId ?? this.appointmentId,
      clientId: clientId ?? this.clientId,
      userId: userId ?? this.userId,
      diagnosis: diagnosis ?? this.diagnosis,
      medicines: medicines ?? this.medicines,
      advice: advice ?? this.advice,
      followUpDate: followUpDate ?? this.followUpDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Medicine {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String? notes;

  Medicine({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'notes': notes,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      frequency: map['frequency'] ?? '',
      duration: map['duration'] ?? '',
      notes: map['notes'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Medicine.fromJson(String source) => Medicine.fromMap(json.decode(source));

  Medicine copyWith({
    String? name,
    String? dosage,
    String? frequency,
    String? duration,
    String? notes,
  }) {
    return Medicine(
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
    );
  }
} 