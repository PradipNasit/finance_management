import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/format_utils.dart';
import '../../controllers/home_screen_controller.dart';
import '../../../routes/app_routes.dart';

class HomeScreen extends GetView<HomeScreenController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.accounts),
        actions: [
          IconButton(
            tooltip: AppStrings.logout,
            onPressed: controller.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.accounts.isEmpty) {
              return _EmptyState(
                onAdd: () => _showAddAccountSheet(context),
              );
            }

            return RefreshIndicator(
              onRefresh: controller.fetchAccounts,
              child: ListView.separated(
                itemCount: controller.accounts.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, i) {
                  final account = controller.accounts[i];
                  final balance = controller.balanceFor(account.id);
                  final isDeleting = controller.isDeletingAccount(account.id);
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18.r),
                      onTap: () => Get.toNamed(AppRoutes.accountDetail, arguments: account),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          children: [
                            Container(
                              width: 42.w,
                              height: 42.w,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14.r),
                                color: Theme.of(context).colorScheme.primaryContainer,
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                                size: 22.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    account.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Balance: ${FormatUtils.currency.format(balance)}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: AppStrings.delete,
                              onPressed: isDeleting ? null : () => controller.deleteAccount(account.id),
                              icon: isDeleting
                                  ? SizedBox(
                                      width: 18.w,
                                      height: 18.w,
                                      child: const CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAccountSheet(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Future<void> _showAddAccountSheet(BuildContext context) async {
    final ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 8.h,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16.h,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.addAccount, style: Theme.of(ctx).textTheme.titleLarge),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: ctrl,
                  decoration: const InputDecoration(labelText: AppStrings.accountName),
                  validator: (v) => (v == null || v.trim().isEmpty) ? AppStrings.requiredField : null,
                ),
                SizedBox(height: 10.h),
                Text(
                  AppStrings.accountSuggestions,
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  children: [
                    _SuggestionChip(
                      label: AppStrings.homeSuggestion,
                      onTap: () => ctrl.text = AppStrings.homeSuggestion,
                    ),
                    _SuggestionChip(
                      label: AppStrings.shopSuggestion,
                      onTap: () => ctrl.text = AppStrings.shopSuggestion,
                    ),
                    _SuggestionChip(
                      label: AppStrings.personalSuggestion,
                      onTap: () => ctrl.text = AppStrings.personalSuggestion,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                FilledButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    await controller.addAccount(ctrl.text.trim());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text(AppStrings.save),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wallet_outlined, size: 48.sp),
            SizedBox(height: 10.h),
            Text(
              AppStrings.noAccountsYet,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6.h),
            Text(
              'Create your first account to start tracking check-ins and check-outs.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 14.h),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text(AppStrings.addAccount),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SuggestionChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(label: Text(label), onPressed: onTap);
  }
}

