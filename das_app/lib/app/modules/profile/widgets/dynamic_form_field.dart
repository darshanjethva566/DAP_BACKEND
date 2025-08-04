import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:das_app/app/data/models/profile_model.dart';
import 'package:das_app/app/core/values/app_colors.dart';

class DynamicFormField extends StatelessWidget {
  final DynamicProfileField field;
  final TextEditingController controller;
  final Function(BuildContext, String)? onDatePick;
  final Function(BuildContext, String)? onTimePick;
  final Function(BuildContext, String)? onColorPick;
  
  const DynamicFormField({
    Key? key,
    required this.field,
    required this.controller,
    this.onDatePick,
    this.onTimePick,
    this.onColorPick,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (field.type) {
      case 'text':
      case 'email':
      case 'phone':
      case 'number':
        return _buildTextFormField(context);
      case 'dropdown':
        return _buildDropdownField(context);
      case 'date':
        return _buildDateField(context);
      case 'time':
        return _buildTimeField(context);
      case 'color':
        return _buildColorField(context);
      default:
        return _buildTextFormField(context);
    }
  }
  
  Widget _buildTextFormField(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: field.label,
          hintText: field.placeholder,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        ),
        keyboardType: _getKeyboardType(),
        inputFormatters: _getInputFormatters(),
        validator: field.isRequired
            ? (value) => value == null || value.isEmpty
                ? 'This field is required'
                : null
            : null,
      ),
    );
  }
  
  Widget _buildDropdownField(BuildContext context) {
    // Convert options to dropdown items
    final items = field.options?.map<DropdownMenuItem<String>>((option) {
      return DropdownMenuItem<String>(
        value: option,
        child: Text(option),
      );
    }).toList() ?? [];
    
    // Add empty option if field is not required
    if (!field.isRequired) {
      items.insert(0, DropdownMenuItem<String>(
        value: '',
        child: Text('-- Select ${field.label} --'),
      ));
    }
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: DropdownButtonFormField<String>(
        value: controller.text.isEmpty ? (field.isRequired ? items.first.value : '') : controller.text,
        decoration: InputDecoration(
          labelText: field.label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        ),
        items: items,
        onChanged: (value) {
          if (value != null) {
            controller.text = value;
          }
        },
        validator: field.isRequired
            ? (value) => value == null || value.isEmpty
                ? 'Please select ${field.label.toLowerCase()}'
                : null
            : null,
      ),
    );
  }
  
  Widget _buildDateField(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: field.label,
          hintText: field.placeholder,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          suffixIcon: Icon(Icons.calendar_today, size: 20.sp),
        ),
        onTap: () {
          if (onDatePick != null) {
            onDatePick!(context, field.id);
          }
        },
        validator: field.isRequired
            ? (value) => value == null || value.isEmpty
                ? 'Please select a date'
                : null
            : null,
      ),
    );
  }
  
  Widget _buildTimeField(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: field.label,
          hintText: field.placeholder,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          suffixIcon: Icon(Icons.access_time, size: 20.sp),
        ),
        onTap: () {
          if (onTimePick != null) {
            onTimePick!(context, field.id);
          }
        },
        validator: field.isRequired
            ? (value) => value == null || value.isEmpty
                ? 'Please select a time'
                : null
            : null,
      ),
    );
  }
  
  Widget _buildColorField(BuildContext context) {
    final Color currentColor = controller.text.startsWith('#')
        ? _hexToColor(controller.text)
        : Colors.blue;
        
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: field.label,
          hintText: field.placeholder,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          suffixIcon: Container(
            margin: EdgeInsets.all(8.r),
            width: 24.w,
            height: 24.h,
            decoration: BoxDecoration(
              color: currentColor,
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(color: Colors.grey),
            ),
          ),
        ),
        onTap: () {
          if (onColorPick != null) {
            onColorPick!(context, field.id);
          }
        },
        validator: field.isRequired
            ? (value) => value == null || value.isEmpty
                ? 'Please select a color'
                : null
            : null,
      ),
    );
  }
  
  TextInputType _getKeyboardType() {
    switch (field.type) {
      case 'email':
        return TextInputType.emailAddress;
      case 'phone':
        return TextInputType.phone;
      case 'number':
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }
  
  List<TextInputFormatter>? _getInputFormatters() {
    if (field.type == 'number') {
      return [FilteringTextInputFormatter.digitsOnly];
    }
    return null;
  }
  
  Color _hexToColor(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }
} 