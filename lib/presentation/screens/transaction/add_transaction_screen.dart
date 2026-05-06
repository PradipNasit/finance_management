import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../data/models/transaction_model.dart';
import '../../controllers/add_transaction_screen_controller.dart';

class AddTransactionScreen extends GetView<AddTransactionScreenController> {
  const AddTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = controller.account;
    if (account == null) {
      return const Scaffold(body: Center(child: Text('Missing account')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.addTransaction)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            Obx(() {
              return SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(value: TransactionType.checkIn, label: Text(AppStrings.checkIn)),
                  ButtonSegment(value: TransactionType.checkOut, label: Text(AppStrings.checkOut)),
                ],
                selected: {controller.selectedType.value},
                onSelectionChanged: controller.changeType,
              );
            }),
            SizedBox(height: 14.h),
            TextField(
              controller: controller.titleController,
              decoration: const InputDecoration(labelText: AppStrings.title),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: controller.amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: AppStrings.amount),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: controller.noteController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: AppStrings.note),
            ),
            SizedBox(height: 18.h),
            Obx(() {
              return FilledButton(
                onPressed: controller.isLoading.value ? null : controller.save,
                child: controller.isLoading.value
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.save),
              );
            }),
          ],
        ),
      ),
    );
  }
}

