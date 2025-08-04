import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:das_app/app/core/values/app_colors.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

class PickerUtils {
  static final ImagePicker _picker = ImagePicker();

  // Date Picker
  static Future<DateTime?> showDatePickerDialog(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final now = DateTime.now();
    return await showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: firstDate ?? now.subtract(const Duration(days: 365)),
      lastDate: lastDate ?? now.add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  // Time Picker
  static Future<TimeOfDay?> showTimePickerDialog(
    BuildContext context, {
    TimeOfDay? initialTime,
  }) async {
    return await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  // Color Picker
  static Future<Color?> showColorPickerDialog(
    BuildContext context, {
    Color? initialColor,
  }) async {
    Color pickedColor = initialColor ?? AppColors.primary;
    Color? result;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pick a color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: pickedColor,
              onColorChanged: (color) {
                pickedColor = color;
              },
              pickerAreaHeightPercent: 0.8,
              enableAlpha: false,
              labelTypes: const [],
              displayThumbColor: true,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Select'),
              onPressed: () {
                result = pickedColor;
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );

    return result;
  }

  // Format color to hex string
  static String colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2, 8)}';
  }

  // Parse hex color string
  static Color hexToColor(String hexString) {
    if (hexString.startsWith('#')) {
      hexString = hexString.substring(1);
    }
    if (hexString.length == 6) {
      hexString = 'FF$hexString';
    }
    return Color(int.parse(hexString, radix: 16));
  }

  // Image Picker from gallery
  static Future<File?> pickImageFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  // Image Picker from camera
  static Future<File?> pickImageFromCamera() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  // Show image source dialog
  static Future<File?> showImageSourceDialog(BuildContext context) async {
    final completer = Completer<File?>();
    bool isCompleted = false;
    
    await showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Image Source'),
          content: const Text('Choose where to pick the image from'),
          actions: <Widget>[
            TextButton(
              child: const Text('Camera'),
              onPressed: () async {
                Navigator.pop(context);
                if (!isCompleted) {
                  isCompleted = true;
                  final image = await pickImageFromCamera();
                  completer.complete(image);
                }
              },
            ),
            TextButton(
              child: const Text('Gallery'),
              onPressed: () async {
                Navigator.pop(context);
                if (!isCompleted) {
                  isCompleted = true;
                  final image = await pickImageFromGallery();
                  completer.complete(image);
                }
              },
            ),
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.pop(context);
                if (!isCompleted) {
                  isCompleted = true;
                  completer.complete(null);
                }
              },
            ),
          ],
        );
      },
    ).then((_) {
      // If dialog is dismissed without selecting anything
      if (!isCompleted) {
        isCompleted = true;
        completer.complete(null);
      }
    });
    
    // Wait for the result from the completer
    return completer.future;
  }
  
  // Download image from URL and store locally
  static Future<File?> downloadImage(String imageUrl) async {
    try {
      // Get the temporary directory of the device
      final Directory tempDir = await getTemporaryDirectory();
      
      // Generate a unique filename
      final String fileName = 'img_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageUrl)}';
      final String filePath = '${tempDir.path}/$fileName';
      
      // Download the image
      final http.Response response = await http.get(Uri.parse(imageUrl));
      
      // Save the image to the file system
      final File file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      
      return file;
    } catch (e) {
      print('Error downloading image: $e');
      return null;
    }
  }
  
  // Format time string from TimeOfDay
  static String formatTimeOfDay(TimeOfDay timeOfDay) {
    final now = DateTime.now();
    final dateTime = DateTime(
      now.year, 
      now.month, 
      now.day, 
      timeOfDay.hour, 
      timeOfDay.minute
    );
    return DateFormat('h:mm a').format(dateTime);
  }
  
  // Parse time string to TimeOfDay
  static TimeOfDay? parseTimeString(String timeString) {
    try {
      final format = DateFormat.jm(); // Use the locale-based format for parsing
      final dateTime = format.parse(timeString);
      return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
    } catch (e) {
      return null;
    }
  }
} 