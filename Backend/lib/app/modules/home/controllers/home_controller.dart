import 'package:get/get.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/repositories/auth_repository.dart';
import 'package:das_app/app/routes/app_pages.dart';

class HomeController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  
  // Current user
  final Rx<User?> currentUser = Rx<User?>(null);
  
  // Selected tab index - separate for each role
  final clientSelectedIndex = 0.obs;
  final userSelectedIndex = 0.obs;
  
  @override
  void onInit() {
    super.onInit();
    getCurrentUser();
  }
  
  // Get current user
  Future<void> getCurrentUser() async {
    final user = await _authRepository.getCurrentUser();
    currentUser.value = user;
  }
  
  // Change tab based on role
  void changeTab(int index) {
    if (isClient) {
      clientSelectedIndex.value = index;
    } else {
      userSelectedIndex.value = index;
    }
  }
  
  // Get the current selected index based on role
  int get selectedIndex => isClient ? clientSelectedIndex.value : userSelectedIndex.value;
  
  // Logout
  Future<void> logout() async {
    final success = await _authRepository.logout();
    if (success) {
      Get.offAllNamed(Routes.LOGIN);
    }
  }
  
  // Toggle duty status (for client users)
  Future<void> toggleDutyStatus(bool isOnDuty) async {
    if (currentUser.value?.role == 'client') {
      final updatedUser = await _authRepository.toggleDutyStatus(isOnDuty);
      if (updatedUser != null) {
        currentUser.value = updatedUser;
      }
    }
  }
  
  // Check if user is client
  bool get isClient => currentUser.value?.role == 'client';
  
  // Check if client is on duty
  bool get isOnDuty => currentUser.value?.isOnDuty ?? false;
} 