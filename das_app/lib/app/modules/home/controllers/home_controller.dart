import 'package:get/get.dart';
import 'package:das_app/app/data/services/auth_service.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/routes/app_pages.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  // Selected tab indices (maintained separately for clients and users)
  final clientSelectedIndex = 0.obs;
  final userSelectedIndex = 0.obs;
  
  // Provider availability status (for client users)
  final isDutyOn = false.obs;
  
  // User info
  Rx<UserModel?> get currentUser => _authService.currentUser;
  
  // Make auth service accessible to the view for role checking
  AuthService get authService => _authService;
  
  @override
  void onInit() {
    super.onInit();
    
    // Reset to first tab when opening
    clientSelectedIndex.value = 0;
    userSelectedIndex.value = 0;
    
    // Debug print current user role
    print("HOME CONTROLLER init: Role=${_authService.currentUser.value?.role}");
    print("HOME CONTROLLER init: IsClient=${_authService.isClient}");
  }
  
  // Tab selection handler
  void changeTab(int index) {
    if (_authService.isClient) {
      clientSelectedIndex.value = index;
    } else {
      userSelectedIndex.value = index;
    }
  }
  
  // Logout
  void logout() async {
    await _authService.logout();
    Get.offAllNamed(Routes.LOGIN);
  }
  
  // Toggle provider duty status
  void toggleDutyStatus() {
    isDutyOn.value = !isDutyOn.value;
    Get.snackbar(
      'Status Updated',
      isDutyOn.value 
          ? 'You are now available for appointments' 
          : 'You are now unavailable for appointments',
    );
  }
  
  // Update helper methods to use auth service
  bool get isClient => _authService.isClient;
  bool get isUser => _authService.isUser;
  
  // Add this to handle navigation to the correct appointments view based on user role
  void goToAppointments() {
    if (_authService.isClient) {
      Get.toNamed(Routes.CLIENT_APPOINTMENTS);
    } else {
      Get.toNamed(Routes.USER_APPOINTMENTS);
    }
  }
} 