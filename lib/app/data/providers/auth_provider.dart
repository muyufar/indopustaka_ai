import 'package:get/get.dart';

class User {
  final String id;
  final String idSekolah;

  User({
    required this.id,
    required this.idSekolah,
  });
}

class AuthProvider extends GetxController {
  final Rx<User?> _user = Rx<User?>(null);

  User? get user => _user.value;

  void setUser(User user) {
    _user.value = user;
  }

  void clearUser() {
    _user.value = null;
  }
}
