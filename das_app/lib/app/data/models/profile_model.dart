import 'dart:convert';

class DynamicProfileField {
  final String id;
  final String label;
  final String type; // text, phone, email, date, dropdown, etc.
  final bool isRequired;
  final String? placeholder;
  final List<String>? options; // For dropdown type
  String? value;

  DynamicProfileField({
    required this.id,
    required this.label,
    required this.type,
    this.isRequired = false,
    this.placeholder,
    this.options,
    this.value,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'type': type,
      'isRequired': isRequired,
      'placeholder': placeholder,
      'options': options,
      'value': value,
    };
  }

  factory DynamicProfileField.fromMap(Map<String, dynamic> map) {
    return DynamicProfileField(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      type: map['type'] ?? 'text',
      isRequired: map['isRequired'] ?? false,
      placeholder: map['placeholder'],
      options: map['options'] != null ? List<String>.from(map['options']) : null,
      value: map['value'],
    );
  }

  String toJson() => json.encode(toMap());

  factory DynamicProfileField.fromJson(String source) =>
      DynamicProfileField.fromMap(json.decode(source));

  DynamicProfileField copyWith({
    String? id,
    String? label,
    String? type,
    bool? isRequired,
    String? placeholder,
    List<String>? options,
    String? value,
  }) {
    return DynamicProfileField(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      isRequired: isRequired ?? this.isRequired,
      placeholder: placeholder ?? this.placeholder,
      options: options ?? this.options,
      value: value ?? this.value,
    );
  }
}

class UserProfileTemplate {
  final String id;
  final String name;
  final List<DynamicProfileField> fields;
  
  UserProfileTemplate({
    required this.id,
    required this.name,
    required this.fields,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'fields': fields.map((x) => x.toMap()).toList(),
    };
  }

  factory UserProfileTemplate.fromMap(Map<String, dynamic> map) {
    return UserProfileTemplate(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      fields: List<DynamicProfileField>.from(
          map['fields']?.map((x) => DynamicProfileField.fromMap(x)) ?? []),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserProfileTemplate.fromJson(String source) =>
      UserProfileTemplate.fromMap(json.decode(source));

  // Default user profile template with basic fields
  static UserProfileTemplate defaultUserTemplate() {
    return UserProfileTemplate(
      id: 'default_user',
      name: 'Default User Profile',
      fields: [
        DynamicProfileField(
          id: 'name',
          label: 'Full Name',
          type: 'text',
          isRequired: true,
          placeholder: 'Enter your full name',
        ),
        DynamicProfileField(
          id: 'email',
          label: 'Email Address',
          type: 'email',
          isRequired: true,
          placeholder: 'Enter your email address',
        ),
        DynamicProfileField(
          id: 'phone',
          label: 'Phone Number',
          type: 'phone',
          isRequired: true,
          placeholder: 'Enter your phone number',
        ),
        DynamicProfileField(
          id: 'address',
          label: 'Address',
          type: 'text',
          isRequired: false,
          placeholder: 'Enter your address',
        ),
        DynamicProfileField(
          id: 'dob',
          label: 'Date of Birth',
          type: 'date',
          isRequired: false,
          placeholder: 'Select your date of birth',
        ),
        DynamicProfileField(
          id: 'gender',
          label: 'Gender',
          type: 'dropdown',
          isRequired: false,
          placeholder: 'Select your gender',
          options: ['Male', 'Female', 'Other', 'Prefer not to say'],
        ),
      ],
    );
  }
}

class BusinessProfileTemplate {
  final String id;
  final String name;
  final List<DynamicProfileField> fields;
  
  BusinessProfileTemplate({
    required this.id,
    required this.name,
    required this.fields,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'fields': fields.map((x) => x.toMap()).toList(),
    };
  }

  factory BusinessProfileTemplate.fromMap(Map<String, dynamic> map) {
    return BusinessProfileTemplate(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      fields: List<DynamicProfileField>.from(
          map['fields']?.map((x) => DynamicProfileField.fromMap(x)) ?? []),
    );
  }

  String toJson() => json.encode(toMap());

  factory BusinessProfileTemplate.fromJson(String source) =>
      BusinessProfileTemplate.fromMap(json.decode(source));

  // Default business profile template with basic fields
  static BusinessProfileTemplate defaultBusinessTemplate() {
    return BusinessProfileTemplate(
      id: 'default_business',
      name: 'Default Business Profile',
      fields: [
        DynamicProfileField(
          id: 'businessName',
          label: 'Business Name',
          type: 'text',
          isRequired: true,
          placeholder: 'Enter your business name',
        ),
        DynamicProfileField(
          id: 'businessEmail',
          label: 'Business Email',
          type: 'email',
          isRequired: true,
          placeholder: 'Enter your business email',
        ),
        DynamicProfileField(
          id: 'businessPhone',
          label: 'Business Phone',
          type: 'phone',
          isRequired: true,
          placeholder: 'Enter your business phone',
        ),
        DynamicProfileField(
          id: 'businessAddress',
          label: 'Business Address',
          type: 'text',
          isRequired: true,
          placeholder: 'Enter your business address',
        ),
        DynamicProfileField(
          id: 'businessType',
          label: 'Business Type',
          type: 'dropdown',
          isRequired: true,
          placeholder: 'Select your business type',
          options: ['Medical Clinic', 'Dental Clinic', 'Spa', 'Salon', 'Therapy', 'Other'],
        ),
        DynamicProfileField(
          id: 'businessDescription',
          label: 'Business Description',
          type: 'text',
          isRequired: false,
          placeholder: 'Enter a description of your business',
        ),
        DynamicProfileField(
          id: 'website',
          label: 'Website',
          type: 'text',
          isRequired: false,
          placeholder: 'Enter your business website',
        ),
        DynamicProfileField(
          id: 'appointmentDuration',
          label: 'Default Appointment Duration (minutes)',
          type: 'number',
          isRequired: true,
          placeholder: 'Enter default appointment duration',
          value: '30',
        ),
        DynamicProfileField(
          id: 'openingTime',
          label: 'Opening Time',
          type: 'time',
          isRequired: true,
          placeholder: 'Select your opening time',
          value: '09:00',
        ),
        DynamicProfileField(
          id: 'closingTime',
          label: 'Closing Time',
          type: 'time',
          isRequired: true,
          placeholder: 'Select your closing time',
          value: '17:00',
        ),
      ],
    );
  }
} 