import 'package:get/get.dart';
import '../controllers/category_books_controller.dart';

class CategoryBooksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryBooksController>(
      () => CategoryBooksController(
        jenjang: Get.arguments['jenjang'],
        category: Get.arguments['category'],
        categoryName: Get.arguments['categoryName'],
      ),
    );
  }
}
