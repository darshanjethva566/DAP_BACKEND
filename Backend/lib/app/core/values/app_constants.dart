class AppConstants {
  // API
  static const String baseUrl = 'http://10.0.2.2:5000/api';  // For Android emulator
  // static const String baseUrl = 'http://localhost:5000/api';  // For iOS simulator
  
  // Storage Keys
  static const String storageUserToken = 'user_token';
  static const String storageUserData = 'user_data';
  static const String storageTheme = 'app_theme';
  
  // Animation Durations
  static const Duration kAnimationDuration = Duration(milliseconds: 300);
  static const Duration kSlowAnimationDuration = Duration(milliseconds: 500);
  
  // Dimensions
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultRadius = 8.0;
  static const double largeRadius = 16.0;
  
  // Sizes
  static const double buttonHeight = 48.0;
  static const double inputHeight = 56.0;
  
  // Mock data for testing
  static const dummyProfileImage = 'https://ui-avatars.com/api/?name=User&background=random';
} 