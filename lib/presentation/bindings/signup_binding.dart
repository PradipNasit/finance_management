import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/signup_screen_controller.dart';

class SignupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SignupScreenController>(() => SignupScreenController(Get.find<AuthController>()));
  }
}

