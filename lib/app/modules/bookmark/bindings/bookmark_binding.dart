import 'package:get/get.dart';
import '../controllers/bookmark_controller.dart';
import '../../../data/services/auth_service.dart';

class BookmarkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthService>(() => AuthService());
    Get.lazyPut<BookmarkController>(() => BookmarkController());
  }
}
