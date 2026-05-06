import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/account_model.dart';
import '../../data/models/transaction_model.dart';
import 'account_controller.dart';
import 'transaction_controller.dart';

class AddTransactionScreenController extends GetxController {
  final TransactionController _transactions;

  AddTransactionScreenController(this._transactions);

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  final selectedType = TransactionType.checkIn.obs;
  AccountModel? account;
  RxBool get isLoading => _transactions.isLoading;

  @override
  void onInit() {
    super.onInit();
    account = Get.arguments as AccountModel?;
    final current = account;
    if (current != null) {
      _transactions.loadAccount(current.id);
    }
  }

  void changeType(Set<TransactionType> values) {
    selectedType.value = values.first;
  }

  Future<void> save() async {
    final title = titleController.text.trim();
    final amount = double.tryParse(amountController.text.trim());
    final note = noteController.text.trim().isEmpty ? null : noteController.text.trim();

    if (title.isEmpty) {
      Get.snackbar(AppStrings.validation, AppStrings.titleRequired);
      return;
    }
    if (amount == null || amount <= 0) {
      Get.snackbar(AppStrings.validation, AppStrings.amountInvalid);
      return;
    }

    await _transactions.addTransaction(
      type: selectedType.value,
      title: title,
      amount: amount,
      note: note,
    );
    await Get.find<AccountController>().fetchAccounts();
    Get.back<void>();
  }

  @override
  void onClose() {
    titleController.dispose();
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }
}

