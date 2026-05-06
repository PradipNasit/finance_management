import 'package:get/get.dart';

import '../../data/models/account_model.dart';
import 'account_controller.dart';
import 'auth_controller.dart';

class HomeScreenController extends GetxController {
  final AuthController _auth;
  final AccountController _accounts;

  HomeScreenController(this._auth, this._accounts);

  @override
  void onReady() {
    super.onReady();
    fetchAccounts();
  }

  RxBool get isLoading => _accounts.isLoading;
  List<AccountModel> get accounts => _accounts.accounts;

  Future<void> logout() => _auth.logout();
  Future<void> fetchAccounts() => _accounts.fetchAccounts();
  Future<void> addAccount(String name) => _accounts.addAccount(name);
  Future<void> deleteAccount(String id) => _accounts.deleteAccount(id);
  double balanceFor(String accountId) => _accounts.balanceFor(accountId);
  bool isDeletingAccount(String accountId) => _accounts.isDeletingAccount(accountId);
}

