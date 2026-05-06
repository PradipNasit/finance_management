import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/auth_repository.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<AuthController>()) return;

    final client = Supabase.instance.client;
    Get.lazyPut<AuthRepository>(() => AuthRepository(client));
    Get.lazyPut<AuthController>(() => AuthController(Get.find<AuthRepository>()));
  }
}

