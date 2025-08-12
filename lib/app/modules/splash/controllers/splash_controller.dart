import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../modules/login/views/login_view.dart';
import '../../../modules/login/bindings/login_binding.dart';

class SplashController extends GetxController {
  // Use multiple fallbacks to ensure navigation happens

  @override
  void onInit() {
    super.onInit();

    if (kDebugMode) {
      print("SplashController initialized - will navigate in 3 seconds");
    }

    // Simple timeout to navigate away - no dependencies on other services
    Future.delayed(const Duration(seconds: 3), () {
      if (kDebugMode) {
        print("Navigation timeout fired - going to login screen");
      }
      navigateToLogin();
    });
  }

  void navigateToLogin() {
    if (kDebugMode) {
      print("Attempting navigation to login screen");
    }

    try {
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      if (kDebugMode) {
        print("Error during navigation: $e");
      }

      // Emergency fallback using Get.off instead of offAllNamed
      try {
        Get.off(
          () => const LoginView(),
          binding: LoginBinding(),
          transition: Transition.fade,
        );
      } catch (e) {
        if (kDebugMode) {
          print("Critical navigation error: $e");
        }
      }
    }
  }
}
