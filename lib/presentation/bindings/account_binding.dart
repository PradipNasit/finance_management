import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/account_repository.dart';
import '../controllers/account_controller.dart';
import '../controllers/auth_controller.dart';

class AccountBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<AccountController>()) return;

    final client = Supabase.instance.client;
    Get.lazyPut<AccountRepository>(() => AccountRepository(client));
    Get.lazyPut<AccountController>(
      () => AccountController(Get.find<AccountRepository>(), Get.find<AuthController>()),
    );
  }
}

