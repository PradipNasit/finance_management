import 'package:get/get.dart';

import '../controllers/add_transaction_screen_controller.dart';
import '../controllers/transaction_controller.dart';

class AddTransactionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddTransactionScreenController>(
      () => AddTransactionScreenController(Get.find<TransactionController>()),
    );
  }
}

