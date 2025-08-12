import 'package:get/get.dart';
import '../controllers/all_newest_books_controller.dart';

class AllNewestBooksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AllNewestBooksController>(() => AllNewestBooksController());
  }
}
