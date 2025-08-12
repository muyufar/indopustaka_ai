import 'package:get/get.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/reading_goal_service.dart';
import '../../../data/services/book_borrow_service.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/bookmark_service.dart';
import 'package:flutter/material.dart';

class BookDetailController extends GetxController {
  final ReadingGoalService _readingGoalService = Get.find<ReadingGoalService>();
  final BookBorrowService _bookBorrowService = BookBorrowService();
  final AuthService _authService = Get.find<AuthService>();
  final BookmarkService _bookmarkService = BookmarkService();

  late Rx<BookModel> book;
  RxBool isFavorite = false.obs;
  RxBool isLoading = false.obs;
  RxBool canBorrow = true.obs;
  RxString errorMessage = ''.obs;
  RxString borrowMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    print('=== DEBUG: BookDetailController onInit ===');
    book = (Get.arguments as BookModel).obs;
    print('Book Data: ${book.value.toJson()}');

    if (!_authService.isLoggedIn) {
      print('Error: User not logged in');
      errorMessage.value = 'Silakan login terlebih dahulu';
      return;
    }

    final userId = _authService.user.value?.usernameSiswa ?? '';
    final schoolId = _authService.school.value?.idSekolah ?? '';

    print('User Data:');
    print('- userId: $userId');
    print('- schoolId: $schoolId');

    if (userId.isEmpty || schoolId.isEmpty) {
      print('Error: User data incomplete');
      errorMessage.value = 'Data user tidak lengkap. Silakan login ulang.';
      return;
    }

    _checkBookStatus(userId: userId, schoolId: schoolId);
  }

  Future<void> _checkBookStatus({
    required String userId,
    required String schoolId,
  }) async {
    print('=== DEBUG: Checking Book Status ===');
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('Calling getBookDetailStatus...');
      final status = await _bookBorrowService.getBookDetailStatus(
        userId: userId,
        bookId: book.value.id,
        schoolId: schoolId,
      );

      print('Status Response: $status');

      // Status dari API:
      // false = sedang dipinjam
      // true = bisa dipinjam
      canBorrow.value = status['status'];
      borrowMessage.value = status['message'];

      // Sinkronkan status bookmark
      if (status.containsKey('is_bookmarked')) {
        isFavorite.value = status['is_bookmarked'] == true;
        print('DEBUG: isFavorite loaded from API = ${isFavorite.value}');
      }

      print('Updated UI State:');
      print('- canBorrow: ${canBorrow.value}');
      print('- borrowMessage: ${borrowMessage.value}');
    } catch (e) {
      print('Error in _checkBookStatus: $e');
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      print('isLoading set to false');
    }
  }

  Future<void> toggleFavorite() async {
    try {
      final userId = _authService.user.value?.usernameSiswa ?? '';
      final schoolId = _authService.school.value?.idSekolah ?? '';
      final idBuku = book.value.id;
      if (userId.isEmpty || schoolId.isEmpty) {
        throw Exception('Data user tidak lengkap. Silakan login ulang.');
      }
      isLoading.value = true;
      final added = await _bookmarkService.toggleBookmark(
        idUser: userId,
        idSekolah: schoolId,
        idBuku: idBuku,
      );
      isFavorite.value = added;
      Get.snackbar(
        'Bookmark',
        added ? 'Buku ditambahkan ke bookmark.' : 'Bookmark dihapus.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: added ? Colors.green : Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> borrowBook() async {
    print('=== DEBUG: Borrowing Book ===');
    try {
      isLoading.value = true;
      errorMessage.value = '';

      if (!_authService.isLoggedIn) {
        throw Exception('Silakan login terlebih dahulu');
      }

      final userId = _authService.user.value?.usernameSiswa ?? '';
      final schoolId = _authService.school.value?.idSekolah ?? '';

      print('User Data for Borrow:');
      print('- userId: $userId');
      print('- schoolId: $schoolId');

      if (userId.isEmpty || schoolId.isEmpty) {
        print('Error: User data incomplete for borrowing');
        throw Exception('Data user tidak lengkap. Silakan login ulang.');
      }

      print('Calling borrowBook service...');
      await _bookBorrowService.borrowBook(
        userId: userId,
        schoolId: schoolId,
        jenjang: book.value.jenjang,
        bookId: book.value.id,
      );

      print('Book borrowed successfully, updating reading time...');
      // Update reading time
      _readingGoalService.updateReadingTime(15); // 15 minutes of reading

      print('Showing success snackbar...');
      // Show success message with better UI
      Get.snackbar(
        'Berhasil',
        'Buku berhasil dipinjam',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        shouldIconPulse: true,
        barBlur: 20,
      );

      print('Updating UI state after successful borrow...');
      // Update status setelah berhasil meminjam
      canBorrow.value = false;
      borrowMessage.value = 'Buku sedang dipinjam. Kembalikan?';

      print('Waiting for snackbar to complete...');
      // Tunggu snackbar selesai sebelum kembali
      await Future.delayed(const Duration(seconds: 2));
      print('Navigating back...');
      Get.back();
    } catch (e) {
      print('Error in borrowBook: $e');
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        icon: const Icon(Icons.error, color: Colors.white),
        shouldIconPulse: true,
        barBlur: 20,
      );
    } finally {
      isLoading.value = false;
      print('isLoading set to false');
    }
  }
}
