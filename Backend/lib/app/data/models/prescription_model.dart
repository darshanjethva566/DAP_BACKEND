import 'package:json_annotation/json_annotation.dart';

part 'prescription_model.g.dart';

@JsonSerializable()
class Prescription {
  @JsonKey(name: '_id')
  final String? id;
  
  @JsonKey(name: 'appointmentId')
  final String? appointmentId;
  
  final String? fileUrl;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  Prescription({
    this.id,
    this.appointmentId,
    this.fileUrl,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) => _$PrescriptionFromJson(json);
  
  Map<String, dynamic> toJson() => _$PrescriptionToJson(this);

  Prescription copyWith({
    String? id,
    String? appointmentId,
    String? fileUrl,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return Prescription(
      id: id ?? this.id,
      appointmentId: appointmentId ?? this.appointmentId,
      fileUrl: fileUrl ?? this.fileUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
} 