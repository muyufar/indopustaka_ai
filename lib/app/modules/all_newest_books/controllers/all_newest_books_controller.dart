import 'package:get/get.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/book_service.dart';

class AllNewestBooksController extends GetxController {
  final BookService _bookService = Get.find<BookService>();

  RxList<BookModel> books = <BookModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isLoadingMore = false.obs;
  RxBool hasMore = true.obs;
  int limit = 10;
  int currentPage = 0; // Track current page number

  @override
  void onInit() {
    super.onInit();
    fetchBooks();
  }

  Future<void> fetchBooks({bool loadMore = false}) async {
    if (isLoading.value || isLoadingMore.value) return;
    if (loadMore) {
      isLoadingMore.value = true;
      currentPage += 1; // Increment page number
    } else {
      isLoading.value = true;
      currentPage = 0; // Reset page number
      books.clear();
      hasMore.value = true;
    }

    try {
      final offset =
          currentPage * limit; // Calculate offset based on page number
      final newBooks =
          await _bookService.fetchNewestBooks(limit: limit, offset: offset);
      if (newBooks.length < limit) {
        hasMore.value = false;
      }
      books.addAll(newBooks);
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }
}
