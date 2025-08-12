import 'package:get/get.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/book_service.dart';

class CategoryBooksController extends GetxController {
  final BookService _bookService = Get.find<BookService>();

  RxList<BookModel> books = <BookModel>[].obs;
  RxBool isLoading = false.obs;

  final String jenjang;
  final String category;
  final String categoryName;

  CategoryBooksController({
    required this.jenjang,
    required this.category,
    required this.categoryName,
  });

  @override
  void onInit() {
    super.onInit();
    fetchBooks();
  }

  Future<void> fetchBooks() async {
    isLoading.value = true;
    books.clear();
    try {
      final newBooks = await _bookService.fetchBooksByCategory(
        jenjang: jenjang,
        category: category,
        page: 1,
      );
      books.addAll(newBooks);
    } finally {
      isLoading.value = false;
    }
  }
}
