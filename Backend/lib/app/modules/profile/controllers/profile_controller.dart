import 'package:get/get.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/repositories/auth_repository.dart';
import 'package:das_app/app/routes/app_pages.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  
  // Current user
  final Rx<User?> currentUser = Rx<User?>(null);
  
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
  
  // Logout
  Future<void> logout() async {
    final success = await _authRepository.logout();
    if (success) {
      Get.offAllNamed(Routes.LOGIN);
    }
  }
  
  // Check if user is client
  bool get isClient => currentUser.value?.role == 'client';
} 