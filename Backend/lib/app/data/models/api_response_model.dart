import 'package:json_annotation/json_annotation.dart';

part 'api_response_model.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final bool status;
  final String? message;
  final T? data;
  final String? token;

  ApiResponse({
    required this.status,
    this.message,
    this.data,
    this.token,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$ApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);

  // Convenience method for handling API response
  bool get isSuccess => status;
  bool get hasData => data != null;
  bool get hasToken => token != null && token!.isNotEmpty;
} 