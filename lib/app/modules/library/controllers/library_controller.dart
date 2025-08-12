import 'package:get/get.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/book_service.dart';
import '../../../data/services/book_borrow_service.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/models/borrowed_book_model.dart';
import '../../../routes/app_pages.dart';

class LibraryController extends GetxController {
  final BookService _bookService = Get.find<BookService>();
  final BookBorrowService _bookBorrowService = BookBorrowService();
  final AuthService _authService = Get.find<AuthService>();

  RxList<BookModel> get allBooks => _bookService.allBooks;
  RxList<BorrowedBookModel> borrowedBooks = <BorrowedBookModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadBorrowedBooks();
  }

  Future<void> loadBorrowedBooks() async {
    isLoading.value = true;
    try {
      final userId = _authService.user.value?.usernameSiswa ?? '';
      final schoolId = _authService.school.value?.idSekolah ?? '';

      print('=== Load Borrowed Books Debug ===');
      print('User Data:');
      print('- Username: ${_authService.user.value?.usernameSiswa}');
      print('- Nama: ${_authService.user.value?.namaSiswa}');
      print('- School ID: ${_authService.school.value?.idSekolah}');
      print('- School Name: ${_authService.school.value?.namaSekolah}');

      if (userId.isEmpty || schoolId.isEmpty) {
        throw Exception('Data user tidak lengkap. Silakan login ulang.');
      }

      final books = await _bookBorrowService.getBorrowedBooks(userId);
      borrowedBooks.value = books;

      print('Loaded ${books.length} borrowed books');
      print('=== End Load Borrowed Books Debug ===');
    } catch (e) {
      print('Error loading borrowed books: $e');
      borrowedBooks.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToBookDetails(dynamic book) {
    Get.toNamed(Routes.BOOK_DETAIL, arguments: book);
  }
}
