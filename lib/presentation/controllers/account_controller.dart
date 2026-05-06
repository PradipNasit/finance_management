import 'package:get/get.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/account_model.dart';
import '../../data/repositories/account_repository.dart';
import 'auth_controller.dart';

class AccountController extends GetxController {
  final AccountRepository _repo;
  final AuthController _auth;

    AccountController(this._repo, this._auth);

  final RxBool isLoading = false.obs;
  final RxList<AccountModel> accounts = <AccountModel>[].obs;
  final RxMap<String, double> balancesByAccountId = <String, double>{}.obs;
  final RxSet<String> deletingAccountIds = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAccounts();
  }

  Future<void> fetchAccounts() async {
    final userId = _auth.session?.user.id;
    if (userId == null) {
      clearData();
      return;
    }

    try {
      isLoading.value = true;
      accounts.value = await _repo.fetchAccounts(userId: userId);
      balancesByAccountId.value = await _repo.fetchAccountBalances(userId: userId);
    } catch (e) {
      Get.snackbar(
        'Failed to load accounts',
        ErrorMapper.toUserMessage(e, fallback: 'Could not load accounts. Pull to refresh and try again.'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addAccount(String name) async {
    final userId = _auth.session?.user.id;
    if (userId == null) return;

    try {
      isLoading.value = true;
      await _repo.addAccount(userId: userId, name: name);
      await fetchAccounts();
    } catch (e) {
      Get.snackbar(
        'Failed to add account',
        ErrorMapper.toUserMessage(e, fallback: 'Could not add account. Please try again.'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAccount(String id) async {
    if (deletingAccountIds.contains(id)) return;

    final previousAccounts = List<AccountModel>.from(accounts);
    final previousBalances = Map<String, double>.from(balancesByAccountId);

    accounts.removeWhere((a) => a.id == id);
    balancesByAccountId.remove(id);
    deletingAccountIds.add(id);

    try {
      await _repo.deleteAccount(accountId: id);
    } catch (e) {
      accounts.value = previousAccounts;
      balancesByAccountId.value = previousBalances;
      Get.snackbar(
        'Failed to delete account',
        ErrorMapper.toUserMessage(e, fallback: 'Could not delete account. Please try again.'),
      );
    } finally {
      deletingAccountIds.remove(id);
    }
  }

  double balanceFor(String accountId) => balancesByAccountId[accountId] ?? 0;
  bool isDeletingAccount(String accountId) => deletingAccountIds.contains(accountId);

  void clearData() {
    accounts.clear();
    balancesByAccountId.clear();
  }
}

