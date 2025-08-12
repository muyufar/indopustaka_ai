import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../data/services/auth_service.dart';
import '../data/services/book_service.dart';
import '../data/services/reading_goal_service.dart';

class DependencyInjection {
  static Future<void> init() async {
    try {
      // Initialize services
      if (kDebugMode) {
        print("Initializing AuthService...");
      }
      final authService = await Get.putAsync(() => AuthService().init());

      if (kDebugMode) {
        print("Initializing ReadingGoalService...");
      }
      await Get.putAsync(() => ReadingGoalService().init());

      // Initialize book service after auth service
      // since it depends on the auth service
      if (kDebugMode) {
        print("Initializing BookService...");
      }
      Get.put(BookService());

      if (kDebugMode) {
        print("All services initialized successfully");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error initializing services: $e");
      }
      // Initialize minimal services to at least show the app
      if (!Get.isRegistered<AuthService>()) {
        Get.put(AuthService());
      }
    }
  }
}
