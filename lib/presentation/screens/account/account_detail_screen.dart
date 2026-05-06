import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/pdf_exporter.dart';
import '../../../data/models/transaction_model.dart';
import '../../../routes/app_routes.dart';
import '../../controllers/account_detail_screen_controller.dart';
import '../../controllers/transaction_controller.dart';

class AccountDetailScreen extends GetView<AccountDetailScreenController> {
  const AccountDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = controller.account;

    if (account == null) {
      return const Scaffold(body: Center(child: Text('Missing account')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          IconButton(
            tooltip: AppStrings.exportPdf,
            onPressed: () async {
              try {
                final file = await PdfExporter.exportAccountTransactions(
                  account: account,
                  transactions: controller.filteredTransactions.toList(growable: false),
                  filterLabel: _filterLabel(controller.activeFilter.value),
                  dateRangeLabel: _dateRangeLabel(
                    controller.activeFilter.value,
                    controller.filteredTransactions,
                  ),
                  totalCheckIn: controller.totalCheckIn,
                  totalCheckOut: controller.totalCheckOut,
                  balance: controller.balance,
                );
                await PdfExporter.sharePdf(file);
              } catch (e) {
                Get.snackbar(
                  AppStrings.exportFailedTitle,
                  ErrorMapper.toUserMessage(e, fallback: 'Could not export PDF right now.'),
                );
              }
            },
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          return RefreshIndicator(
            onRefresh: controller.refreshTransactions,
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                            Text(AppStrings.summary, style: Theme.of(context).textTheme.titleMedium),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: _Metric(
                                title: AppStrings.totalCheckIn,
                                value: FormatUtils.currency.format(controller.totalCheckIn),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: _Metric(
                                title: AppStrings.totalCheckOut,
                                value: FormatUtils.currency.format(controller.totalCheckOut),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        _Metric(
                          title: AppStrings.balance,
                          value: FormatUtils.currency.format(controller.balance),
                          emphasize: true,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: AppStrings.searchHint,
                  ),
                  onChanged: controller.search,
                ),
                SizedBox(height: 12.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    _FilterChip(
                      label: AppStrings.all,
                      selected: controller.activeFilter.value == FilterType.all,
                      onTap: () => controller.setFilter(FilterType.all),
                    ),
                    _FilterChip(
                      label: AppStrings.today,
                      selected: controller.activeFilter.value == FilterType.today,
                      onTap: () => controller.setFilter(FilterType.today),
                    ),
                    _FilterChip(
                      label: AppStrings.week,
                      selected: controller.activeFilter.value == FilterType.weekly,
                      onTap: () => controller.setFilter(FilterType.weekly),
                    ),
                    _FilterChip(
                      label: AppStrings.month,
                      selected: controller.activeFilter.value == FilterType.monthly,
                      onTap: () => controller.setFilter(FilterType.monthly),
                    ),
                    _FilterChip(
                      label: AppStrings.year,
                      selected: controller.activeFilter.value == FilterType.yearly,
                      onTap: () => controller.setFilter(FilterType.yearly),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                if (controller.isLoading.value) const Center(child: CircularProgressIndicator()),
                if (!controller.isLoading.value && controller.filteredTransactions.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: Center(
                      child: Text(
                        AppStrings.noTransactionsYet,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ...controller.filteredTransactions.map((t) => _TransactionTile(
                      tx: t,
                      isDeleting: controller.isDeletingTransaction(t.id),
                      onDelete: () => controller.deleteTransaction(t.id),
                    )),
                SizedBox(height: 80.h),
              ],
            ),
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(AppRoutes.addTransaction, arguments: account),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String title;
  final String value;
  final bool emphasize;

  const _Metric({required this.title, required this.value, this.emphasize = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          SizedBox(height: 6.h),
          Text(
            value,
            style: emphasize
                ? Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)
                : Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  final bool isDeleting;
  final VoidCallback onDelete;

  const _TransactionTile({required this.tx, required this.onDelete, required this.isDeleting});

  @override
  Widget build(BuildContext context) {
    final isIn = tx.type == TransactionType.checkIn;
    final color = isIn ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error;

    return Card(
      child: ListTile(
        leading: Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(isIn ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: color),
        ),
        title: Text(tx.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${isIn ? AppStrings.checkIn : AppStrings.checkOut} • ${FormatUtils.shortDateTime.format(tx.createdAt)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              FormatUtils.currency.format(tx.amount),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            SizedBox(width: 6.w),
            IconButton(
              tooltip: AppStrings.delete,
              onPressed: isDeleting ? null : onDelete,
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
    );
  }
}

String _filterLabel(FilterType filter) {
  switch (filter) {
    case FilterType.today:
      return AppStrings.today;
    case FilterType.weekly:
      return AppStrings.week;
    case FilterType.monthly:
      return AppStrings.month;
    case FilterType.yearly:
      return AppStrings.year;
    case FilterType.all:
      return AppStrings.all;
  }
}

String _dateRangeLabel(FilterType filter, List<TransactionModel> txs) {
  final now = DateTime.now();

  switch (filter) {
    case FilterType.today:
      final day = DateFormat('dd MMM, yyyy').format(now);
      return '$day - $day';
    case FilterType.weekly:
      final start = now.subtract(Duration(days: now.weekday - 1));
      return '${DateFormat('dd MMM, yyyy').format(start)} - ${DateFormat('dd MMM, yyyy').format(now)}';
    case FilterType.monthly:
      final start = DateTime(now.year, now.month, 1);
      return '${DateFormat('dd MMM, yyyy').format(start)} - ${DateFormat('dd MMM, yyyy').format(now)}';
    case FilterType.yearly:
      final start = DateTime(now.year, 1, 1);
      return '${DateFormat('dd MMM, yyyy').format(start)} - ${DateFormat('dd MMM, yyyy').format(now)}';
    case FilterType.all:
      if (txs.isEmpty) return 'All time';
      final sorted = List<TransactionModel>.from(txs)
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final start = sorted.first.createdAt;
      final end = sorted.last.createdAt;
      return '${DateFormat('dd MMM, yyyy').format(start)} - ${DateFormat('dd MMM, yyyy').format(end)}';
  }
}

