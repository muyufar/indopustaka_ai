import 'package:get/get.dart';
import '../../../data/models/book_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/reading_goal_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/book_service.dart';
import '../../../data/services/reading_goal_service.dart';
import '../../../data/services/bookmark_service.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final BookService _bookService = Get.find<BookService>();
  final ReadingGoalService _readingGoalService = Get.find<ReadingGoalService>();
  final BookmarkService _bookmarkService = BookmarkService();

  RxList<CategoryModel> get categories => _bookService.categories;
  RxList<BookModel> get trendingBooks => _bookService.trendingBooks;
  RxList<BookModel> get recommendedBooks => _bookService.recommendedBooks;
  Rx<ReadingGoalModel> get readingGoal => _readingGoalService.readingGoal;
  RxList<BookModel> bookmarkedBooks = <BookModel>[].obs;

  RxBool isLoading = false.obs;
  RxInt selectedBottomNavIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    print('HomeController.onInit(): Starting to load data...');
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;

    print('HomeController: Loading data from API...');

    // First get categories from API to ensure they load properly
    print('HomeController: Fetching categories from API...');
    await _bookService.getCategories();
    print('HomeController: API Categories loaded: ${categories.length}');

    // If we have categories, list them
    if (categories.isNotEmpty) {
      print('Categories from API:');
      for (var i = 0; i < categories.length; i++) {
        final cat = categories[i];
        print('${i + 1}. ${cat.namaKategori} (${cat.totalBuku} books)');
      }
    } else {
      print('No categories received from API!');
    }

    // Get other book data
    await _bookService.getTrendingBooks();
    await _bookService.getRecommendedBooks();

    // Get bookmarked books
    if (_authService.user.value != null) {
      try {
        final books = await _bookmarkService
            .getBookmarkBooksByUser(_authService.user.value!.usernameSiswa);
        bookmarkedBooks.value = books;
      } catch (e) {
        print('Error loading bookmarked books: $e');
      }
    }

    isLoading.value = false;
    print('HomeController: Data loading complete');
  }

  void navigateToBookDetails(BookModel book) {
    Get.toNamed(Routes.BOOK_DETAIL, arguments: book);
  }

  void navigateToProfileEdit() {
    Get.toNamed(Routes.PROFILE_EDIT);
  }

  void onBottomNavTap(int index) {
    selectedBottomNavIndex.value = index;
    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        Get.toNamed(Routes.LIBRARY);
        break;
      case 2:
        Get.toNamed(Routes.MARKET);
        break;
      case 3:
        Get.toNamed(Routes.SEARCH);
        break;
    }
  }

  void logout() {
    _authService.logout();
    Get.offAllNamed(Routes.LOGIN);
  }

  String get userInitials {
    if (_authService.user.value == null) return '';

    final name = _authService.user.value!.namaSiswa;
    if (name.isEmpty) return '';

    final parts = name.split(' ');
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String get userName {
    return _authService.user.value?.namaSiswa ?? 'Guest';
  }

  String get userSchool {
    return _authService.school.value?.namaSekolah ?? '';
  }

  String get userJenjang => _authService.school.value?.jenjangSekolah ?? '';
}
