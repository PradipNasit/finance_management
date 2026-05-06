import 'package:get/get.dart';

import '../controllers/account_detail_screen_controller.dart';
import '../controllers/transaction_controller.dart';

class AccountDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AccountDetailScreenController>(
      () => AccountDetailScreenController(Get.find<TransactionController>()),
    );
  }
}

