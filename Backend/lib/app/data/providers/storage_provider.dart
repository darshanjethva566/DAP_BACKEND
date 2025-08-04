import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:das_app/app/core/values/app_constants.dart';
import 'package:das_app/app/data/models/user_model.dart';

class StorageProvider {
  // Save token
  static Future<bool> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(AppConstants.storageUserToken, token);
  }

  // Get token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.storageUserToken);
  }

  // Save user data
  static Future<bool> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(
      AppConstants.storageUserData,
      jsonEncode(user.toJson()),
    );
  }

  // Get user data
  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(AppConstants.storageUserData);
    if (userStr != null) {
      return User.fromJson(jsonDecode(userStr));
    }
    return null;
  }

  // Clear user session
  static Future<bool> clearUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.storageUserToken);
    return prefs.remove(AppConstants.storageUserData);
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Save app theme
  static Future<bool> saveTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(AppConstants.storageTheme, theme);
  }

  // Get app theme
  static Future<String?> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.storageTheme);
  }
} 