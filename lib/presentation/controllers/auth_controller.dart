import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';
import 'account_controller.dart';

class AuthController extends GetxController {
  final AuthRepository _repo;

  AuthController(this._repo);

  final RxBool isLoading = false.obs;

  Session? get session => _repo.currentSession;

  Future<void> signUp(String email, String password) async {
    try {
      isLoading.value = true;
      await _repo.signUp(email: email, password: password);
      await Get.find<AccountController>().fetchAccounts();
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar(
        'Sign up failed',
        ErrorMapper.toUserMessage(e, fallback: 'Unable to create account right now.'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      await _repo.login(email: email, password: password);
      await Get.find<AccountController>().fetchAccounts();
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar(
        'Login failed',
        ErrorMapper.toUserMessage(e, fallback: 'Unable to login right now.'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _repo.logout();
      Get.find<AccountController>().clearData();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar(
        'Logout failed',
        ErrorMapper.toUserMessage(e, fallback: 'Unable to logout. Please try again.'),
      );
    } finally {
      isLoading.value = false;
    }
  }
}

