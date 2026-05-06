import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../controllers/login_screen_controller.dart';
import '../../../routes/app_routes.dart';

class LoginScreen extends GetView<LoginScreenController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.login)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(20.w),
          children: [
            SizedBox(height: 12.h),
            Text(
              'Welcome back',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6.h),
            Text(
              'Login to continue tracking your finances.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 22.h),
            TextField(
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: AppStrings.email),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: controller.passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: AppStrings.password),
            ),
            SizedBox(height: 22.h),
            Obx(() {
              return FilledButton(
                onPressed: controller.isLoading.value ? null : controller.submit,
                child: controller.isLoading.value
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(AppStrings.login),
              );
            }),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.signup),
              child: const Text(AppStrings.noAccountPrompt),
            ),
          ],
        ),
      ),
    );
  }
}

