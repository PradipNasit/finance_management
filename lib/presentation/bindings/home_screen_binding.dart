import 'package:get/get.dart';

import '../controllers/account_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/home_screen_controller.dart';

class HomeScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeScreenController>(
      () => HomeScreenController(Get.find<AuthController>(), Get.find<AccountController>()),
    );
  }
}

