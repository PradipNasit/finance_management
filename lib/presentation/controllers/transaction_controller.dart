import 'package:get/get.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/error_mapper.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';
import 'auth_controller.dart';

enum FilterType { all, today, weekly, monthly, yearly }

class TransactionController extends GetxController {
  final TransactionRepository _repo;
  final AuthController _auth;

  TransactionController(this._repo, this._auth);

  final RxBool isLoading = false.obs;
  final RxSet<String> deletingTransactionIds = <String>{}.obs;

  final RxList<TransactionModel> transactions = <TransactionModel>[].obs;
  final RxList<TransactionModel> filteredTransactions = <TransactionModel>[].obs;

  final Rx<FilterType> activeFilter = FilterType.all.obs;
  final RxString activeQuery = ''.obs;

  String? _activeAccountId;

  Future<void> loadAccount(String accountId) async {
    if (_activeAccountId == accountId && transactions.isNotEmpty) return;
    _activeAccountId = accountId;
    await fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    final userId = _auth.session?.user.id;
    final accountId = _activeAccountId;
    if (userId == null || accountId == null) return;

    try {
      isLoading.value = true;
      final list = await _repo.fetchTransactions(userId: userId, accountId: accountId);
      transactions.value = list;
      _applyFilterAndSearch();
    } catch (e) {
      Get.snackbar(
        'Failed to load transactions',
        ErrorMapper.toUserMessage(e, fallback: 'Could not load transactions. Pull to refresh and try again.'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addTransaction({
    required TransactionType type,
    required String title,
    required double amount,
    String? note,
  }) async {
    final userId = _auth.session?.user.id;
    final accountId = _activeAccountId;
    if (userId == null || accountId == null) return;

    try {
      isLoading.value = true;
      await _repo.addTransaction(
        userId: userId,
        accountId: accountId,
        type: type,
        title: title,
        amount: amount,
        note: note,
      );
      await fetchTransactions();
    } catch (e) {
      Get.snackbar(
        'Failed to add transaction',
        ErrorMapper.toUserMessage(e, fallback: 'Could not add transaction. Please try again.'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteTransaction(String id) async {
    if (deletingTransactionIds.contains(id)) return;

    final previous = List<TransactionModel>.from(transactions);
    transactions.removeWhere((t) => t.id == id);
    _applyFilterAndSearch();
    deletingTransactionIds.add(id);

    try {
      await _repo.deleteTransaction(transactionId: id);
    } catch (e) {
      transactions.value = previous;
      _applyFilterAndSearch();
      Get.snackbar(
        'Failed to delete transaction',
        ErrorMapper.toUserMessage(e, fallback: 'Could not delete transaction. Please try again.'),
      );
    } finally {
      deletingTransactionIds.remove(id);
    }
  }

  void setFilter(FilterType filter) {
    activeFilter.value = filter;
    _applyFilterAndSearch();
  }

  void searchTransactions(String query) {
    activeQuery.value = query;
    _applyFilterAndSearch();
  }

  void _applyFilterAndSearch() {
    var list = _applyFilter(transactions, activeFilter.value);

    final q = activeQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((t) {
        final inTitle = t.title.toLowerCase().contains(q);
        final inNote = (t.note ?? '').toLowerCase().contains(q);
        final inAmount = t.amount.toString().contains(q);
        return inTitle || inNote || inAmount;
      }).toList(growable: false);
    }

    filteredTransactions.value = list;
  }

  List<TransactionModel> _applyFilter(List<TransactionModel> list, FilterType filter) {
    final now = DateTime.now();

    switch (filter) {
      case FilterType.today:
        final start = DateUtilsX.startOfDay(now);
        return list.where((t) => t.createdAt.isAfter(start)).toList(growable: false);

      case FilterType.weekly:
        final start = now.subtract(Duration(days: now.weekday - 1));
        final weekStart = DateUtilsX.startOfDay(start);
        return list.where((t) => t.createdAt.isAfter(weekStart)).toList(growable: false);

      case FilterType.monthly:
        final start = DateTime(now.year, now.month, 1);
        return list.where((t) => t.createdAt.isAfter(start)).toList(growable: false);

      case FilterType.yearly:
        final start = DateTime(now.year, 1, 1);
        return list.where((t) => t.createdAt.isAfter(start)).toList(growable: false);

      case FilterType.all:
        return list;
    }
  }

  double get totalCheckIn => filteredTransactions
      .where((t) => t.type == TransactionType.checkIn)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalCheckOut => filteredTransactions
      .where((t) => t.type == TransactionType.checkOut)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get balance => totalCheckIn - totalCheckOut;
  bool isDeletingTransaction(String id) => deletingTransactionIds.contains(id);
}

