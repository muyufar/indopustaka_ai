import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/bookmark_controller.dart';
import '../../../widgets/book_card.dart';

class BookmarkView extends GetView<BookmarkController> {
  const BookmarkView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarked Books'),
        backgroundColor: Colors.deepOrangeAccent,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.isNotEmpty) {
          return Center(child: Text(controller.error.value));
        }
        if (controller.books.isEmpty) {
          return const Center(child: Text('Tidak ada buku di bookmark.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.books.length,
          itemBuilder: (context, index) {
            final book = controller.books[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: BookCard(
                book: book,
                onTap: () {
                  // Navigasi ke detail buku jika perlu
                  // Get.toNamed('/book-detail', arguments: book);
                },
              ),
            );
          },
        );
      }),
    );
  }
}
