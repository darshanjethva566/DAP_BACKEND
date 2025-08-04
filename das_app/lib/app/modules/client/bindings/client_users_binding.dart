import 'package:get/get.dart';
import 'package:das_app/app/data/repositories/user_repository.dart';
import 'package:das_app/app/data/services/user_service.dart';
import 'package:das_app/app/modules/client/controllers/client_users_controller.dart';
import 'package:das_app/app/core/utils/api_service.dart';

class ClientUsersBinding extends Bindings {
  @override
  void dependencies() {
    // ApiService is already registered in DependencyInjection class
    // No need to register it again
    
    // Register user service and repository
    if (!Get.isRegistered<UserService>()) {
      Get.lazyPut<UserService>(() => UserService());
    }
    
    if (!Get.isRegistered<UserRepository>()) {
      Get.lazyPut<UserRepository>(() => UserRepository());
    }
    
    // Register controller
    Get.lazyPut<ClientUsersController>(() => ClientUsersController());
  }
} 