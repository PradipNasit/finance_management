import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'auth_controller.dart';

class LoginScreenController extends GetxController {
  final AuthController _auth;

  LoginScreenController(this._auth);

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  RxBool get isLoading => _auth.isLoading;

  Future<void> submit() async {
    await _auth.login(emailController.text.trim(), passwordController.text);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

