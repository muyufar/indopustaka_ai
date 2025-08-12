import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/book_service.dart';
import '../../../routes/app_pages.dart';

class SearchController extends GetxController {
  final BookService _bookService = Get.find<BookService>();

  final searchController = TextEditingController();
  RxList<BookModel> searchResults = <BookModel>[].obs;
  RxBool isSearching = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Ensure books are loaded for search
    _bookService.getAllBooks();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void search(String query) {
    if (query.isEmpty) {
      searchResults.clear();
      isSearching.value = false;
      return;
    }

    isSearching.value = true;
    searchResults.value = _bookService.searchBooks(query);
  }

  void clearSearch() {
    searchController.clear();
    searchResults.clear();
    isSearching.value = false;
  }

  void navigateToBookDetails(BookModel book) {
    Get.toNamed(Routes.BOOK_DETAIL, arguments: book);
  }
}
