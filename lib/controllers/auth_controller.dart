import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AuthController extends GetxController {
  final _storage = GetStorage();
  final isLoggedIn = false.obs;
  final token = ''.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void checkLoginStatus() {
    final storedToken = _storage.read('token');
    if (storedToken != null) {
      token.value = storedToken;
      isLoggedIn.value = true;
    }
  }

  void login(String newToken) {
    token.value = newToken;
    isLoggedIn.value = true;
    _storage.write('token', newToken);
  }

  void logout() {
    token.value = '';
    isLoggedIn.value = false;
    _storage.remove('token');
  }
}
