import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/data/services/user_service.dart';
import 'package:get/get.dart';

class UserRepository {
  final UserService _service = Get.find<UserService>();

  // Get all users associated with the current client
  Future<List<UserModel>> getUsersByClient() async {
    return await _service.getUsersByClient();
  }
} 