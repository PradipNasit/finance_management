import 'package:get/get.dart';

import '../presentation/bindings/account_binding.dart';
import '../presentation/bindings/account_detail_binding.dart';
import '../presentation/bindings/auth_binding.dart';
import '../presentation/bindings/login_binding.dart';
import '../presentation/bindings/signup_binding.dart';
import '../presentation/bindings/splash_binding.dart';
import '../presentation/bindings/add_transaction_binding.dart';
import '../presentation/bindings/home_binding.dart';
import '../presentation/bindings/home_screen_binding.dart';
import '../presentation/screens/account/account_detail_screen.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/signup_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/transaction/add_transaction_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String accountDetail = '/account';
  static const String addTransaction = '/transaction/add';

  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      bindings: [
        AuthBinding(),
        SplashBinding(),
      ],
    ),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      bindings: [
        AuthBinding(),
        LoginBinding(),
      ],
    ),
    GetPage(
      name: signup,
      page: () => const SignupScreen(),
      bindings: [
        AuthBinding(),
        SignupBinding(),
      ],
    ),
    GetPage(
      name: home,
      page: () => const HomeScreen(),
      bindings: [
        AuthBinding(),
        HomeBinding(),
        HomeScreenBinding(),
      ],
    ),
    GetPage(
      name: accountDetail,
      page: () => const AccountDetailScreen(),
      bindings: [
        AuthBinding(),
        AccountBinding(),
        AccountDetailBinding(),
      ],
    ),
    GetPage(
      name: addTransaction,
      page: () => const AddTransactionScreen(),
      binding: AddTransactionBinding(),
    ),
  ];
}

