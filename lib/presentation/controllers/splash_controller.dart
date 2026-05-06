import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import 'auth_controller.dart';

class SplashController extends GetxController {
  final AuthController _auth;

  SplashController(this._auth);

  @override
  void onInit() {
    super.onInit();
    Future<void>.microtask(_route);
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final next = _auth.session == null ? AppRoutes.login : AppRoutes.home;
    Get.offAllNamed(next);
  }
}

