import 'package:get/get.dart';
import '../../../data/services/bookmark_service.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/auth_service.dart';

class BookmarkController extends GetxController {
  final BookmarkService _bookmarkService = BookmarkService();
  final AuthService _authService = Get.find<AuthService>();

  RxList<BookModel> books = <BookModel>[].obs;
  RxBool isLoading = false.obs;
  RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchBookmarks();
  }

  Future<void> fetchBookmarks() async {
    isLoading.value = true;
    error.value = '';
    try {
      final userId = _authService.user.value?.usernameSiswa ?? '';
      if (userId.isEmpty) throw Exception('User belum login');
      final result = await _bookmarkService.getBookmarkBooksByUser(userId);
      books.assignAll(result);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
