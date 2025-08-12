import 'package:get/get.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/book_service.dart';
import '../../../routes/app_pages.dart';

class MarketController extends GetxController {
  final BookService _bookService = Get.find<BookService>();

  RxList<BookModel> get recommendedBooks => _bookService.recommendedBooks;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadBooks();
  }

  Future<void> loadBooks() async {
    isLoading.value = true;
    await _bookService.getRecommendedBooks();
    isLoading.value = false;
  }

  void navigateToBookDetails(BookModel book) {
    Get.toNamed(Routes.BOOK_DETAIL, arguments: book);
  }
}
