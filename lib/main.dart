import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'app/utils/dependency_injection.dart';
import 'app/modules/login/views/login_view.dart';
import 'app/modules/login/bindings/login_binding.dart';
import 'controllers/auth_controller.dart';

void main() async {
  await GetStorage.init();
  WidgetsFlutterBinding.ensureInitialized();

  // Add global error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      print('Flutter error caught in main.dart: ${details.exception}');
      print(details.stack);
    }
  };

  try {
    // Initialize dependencies before running the app
    if (kDebugMode) {
      print("Starting dependency injection...");
    }
    await DependencyInjection.init();
    Get.put(AuthController());
    if (kDebugMode) {
      print("Dependency injection completed");
    }
  } catch (e) {
    if (kDebugMode) {
      print("Error in main during initialization: $e");
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'IndoPustaka',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      getPages: AppPages.routes,
      defaultTransition: Transition.fade,
      fallbackLocale: const Locale('en', 'US'),
      enableLog: kDebugMode,
      logWriterCallback: (text, {bool isError = false}) {
        if (kDebugMode) {
          print("GetX ${isError ? "ERROR" : "LOG"}: $text");
        }
      },
      unknownRoute: GetPage(
        name: '/notfound',
        page: () => const LoginView(),
        binding: LoginBinding(),
      ),
      onInit: () {
        if (kDebugMode) {
          print("GetMaterialApp initialized");
        }
      },
    );
  }
}
