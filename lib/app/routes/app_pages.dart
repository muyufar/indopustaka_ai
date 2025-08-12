import 'package:get/get.dart';

import '../modules/all_categories/bindings/all_categories_binding.dart';
import '../modules/all_categories/views/all_categories_view.dart';
import '../modules/book_detail/bindings/book_detail_binding.dart';
import '../modules/book_detail/views/book_detail_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/library/bindings/library_binding.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/market/bindings/market_binding.dart';
import '../modules/market/views/market_view.dart';
import '../modules/profile_edit/bindings/profile_edit_binding.dart';
import '../modules/profile_edit/views/profile_edit_view.dart';
import '../modules/search/bindings/search_binding.dart';
import '../modules/search/views/search_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/all_newest_books/bindings/all_newest_books_binding.dart';
import '../modules/all_newest_books/views/all_newest_books_view.dart';
import '../modules/category_books/bindings/category_books_binding.dart';
import '../modules/category_books/views/category_books_view.dart';
import '../modules/library/views/library_view.dart';
import '../modules/library/views/borrowed_book_detail_view.dart';
import '../modules/library/views/shimmer_borrowed_book_detail_view.dart';
import '../../../pages/pdf_viewer_page.dart';
import '../modules/bookmark/bindings/bookmark_binding.dart';
import '../modules/bookmark/views/bookmark_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.LIBRARY,
      page: () => const LibraryView(),
      binding: LibraryBinding(),
    ),
    GetPage(
      name: _Paths.MARKET,
      page: () => const MarketView(),
      binding: MarketBinding(),
    ),
    GetPage(
      name: _Paths.SEARCH,
      page: () => const SearchView(),
      binding: SearchBinding(),
    ),
    GetPage(
      name: _Paths.BOOK_DETAIL,
      page: () => const BookDetailView(),
      binding: BookDetailBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE_EDIT,
      page: () => const ProfileEditView(),
      binding: ProfileEditBinding(),
    ),
    GetPage(
      name: _Paths.ALL_CATEGORIES,
      page: () => const AllCategoriesView(),
      binding: AllCategoriesBinding(),
    ),
    GetPage(
      name: _Paths.ALL_NEWEST_BOOKS,
      page: () => const AllNewestBooksView(),
      binding: AllNewestBooksBinding(),
    ),
    GetPage(
      name: Routes.CATEGORY_BOOKS,
      page: () => const CategoryBooksView(),
      binding: CategoryBooksBinding(),
    ),
    GetPage(
      name: '/borrowed-book-detail',
      page: () => const BorrowedBookDetailView(),
    ),
    GetPage(
      name: '/shimmer-borrowed-book-detail',
      page: () => const ShimmerBorrowedBookDetailView(),
    ),
    GetPage(
      name: '/pdf-viewer',
      page: () {
        print('=== PDF Viewer Route Debug ===');
        print('Arguments received: ${Get.arguments}');
        print('Arguments type: ${Get.arguments.runtimeType}');

        try {
          // Jika argumen adalah String, gunakan sebagai pdfUrl
          if (Get.arguments is String) {
            return PdfViewerPage(
              pdfUrl: Get.arguments as String,
              title: 'PDF Viewer',
            );
          }

          // Jika argumen adalah Map, gunakan format sebelumnya
          final args = Get.arguments as Map<String, dynamic>;
          print('Casted arguments: $args');

          return PdfViewerPage(
            pdfUrl: args['pdfUrl'] as String,
            title: args['title'] as String,
          );
        } catch (e, stackTrace) {
          print('Error in PDF viewer route: $e');
          print('Stack trace: $stackTrace');
          rethrow;
        }
      },
    ),
    GetPage(
      name: _Paths.BOOKMARK,
      page: () => const BookmarkView(),
      binding: BookmarkBinding(),
    ),
  ];
}
