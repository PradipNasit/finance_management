import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/account_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../controllers/account_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/transaction_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final client = Supabase.instance.client;

    Get.put<AuthRepository>(AuthRepository(client), permanent: true);
    Get.put<AccountRepository>(AccountRepository(client), permanent: true);
    Get.put<TransactionRepository>(TransactionRepository(client), permanent: true);

    Get.put<AuthController>(AuthController(Get.find<AuthRepository>()), permanent: true);
    Get.put<AccountController>(
      AccountController(Get.find<AccountRepository>(), Get.find<AuthController>()),
      permanent: true,
    );
    Get.put<TransactionController>(
      TransactionController(Get.find<TransactionRepository>(), Get.find<AuthController>()),
      permanent: true,
    );
  }
}

