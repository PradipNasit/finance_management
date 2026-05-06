import 'package:get/get.dart';

import '../../data/models/account_model.dart';
import '../../data/models/transaction_model.dart';
import 'account_controller.dart';
import 'transaction_controller.dart';

class AccountDetailScreenController extends GetxController {
  final TransactionController _transactions;

  AccountDetailScreenController(this._transactions);

  AccountModel? account;
  RxBool get isLoading => _transactions.isLoading;
  RxList<TransactionModel> get filteredTransactions => _transactions.filteredTransactions;
  Rx<FilterType> get activeFilter => _transactions.activeFilter;
  double get totalCheckIn => _transactions.totalCheckIn;
  double get totalCheckOut => _transactions.totalCheckOut;
  double get balance => _transactions.balance;

  @override
  void onInit() {
    super.onInit();
    account = Get.arguments as AccountModel?;
    final current = account;
    if (current != null) {
      _transactions.loadAccount(current.id);
    }
  }

  Future<void> refreshTransactions() => _transactions.fetchTransactions();
  void search(String q) => _transactions.searchTransactions(q);
  void setFilter(FilterType filter) => _transactions.setFilter(filter);
  bool isDeletingTransaction(String id) => _transactions.isDeletingTransaction(id);
  Future<void> deleteTransaction(String id) async {
    await _transactions.deleteTransaction(id);
    await Get.find<AccountController>().fetchAccounts();
  }
}

