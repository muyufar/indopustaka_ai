import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/category_books_controller.dart';
import '../../../data/models/book_model.dart';
import '../../all_newest_books/views/all_newest_books_view.dart';
import '../../../theme/app_theme.dart';

class CategoryBooksView extends GetView<CategoryBooksController> {
  const CategoryBooksView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.05),
        elevation: 0,
        title: Text(
          controller.categoryName,
          style: const TextStyle(
            color: AppTheme.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.textDark),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          _buildBackground(),
          Obx(() {
            if (controller.isLoading.value) {
              // Skeleton loader: tampilkan 6 GlassBookCard kosong
              return ListView.builder(
                padding: const EdgeInsets.only(
                    top: 90, left: 16, right: 16, bottom: 24),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return _GlassBookCardSkeleton();
                },
              );
            }
            return RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () => controller.fetchBooks(),
              child: ListView.builder(
                padding: const EdgeInsets.only(
                    top: 90, left: 16, right: 16, bottom: 24),
                itemCount: controller.books.length,
                itemBuilder: (context, index) {
                  final book = controller.books[index];
                  return _GlassBookCard(
                      book: book, onTap: () {/* TODO: detail */});
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFe0eafc), Color(0xFFcfdef3)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        // Floating blur shapes
        Positioned(
          top: 80,
          left: -40,
          child: _blurShape(120, 120, Colors.blue.withOpacity(0.18)),
        ),
        Positioned(
          bottom: 60,
          right: -30,
          child: _blurShape(90, 90, Colors.purple.withOpacity(0.15)),
        ),
        Positioned(
          top: 200,
          right: -50,
          child: _blurShape(100, 100, Colors.amber.withOpacity(0.13)),
        ),
      ],
    );
  }

  Widget _blurShape(double w, double h, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: w,
          height: h,
          color: color,
        ),
      ),
    );
  }
}

class _GlassBookCard extends StatelessWidget {
  final BookModel book;
  final VoidCallback? onTap;
  const _GlassBookCard({required this.book, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.55),
              Colors.white.withOpacity(0.25)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blueGrey.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.18),
            width: 1.2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Row(
              children: [
                // Cover 3D berdiri
                Container(
                  width: 88,
                  height: 124,
                  margin: const EdgeInsets.all(4),
                  child: bookStandingCover(book.cover, width: 70, height: 100),
                ),
                // Details
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          book.title,
                          style: AppTheme.headingSmall.copyWith(
                              fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'By ${book.author}',
                          style: AppTheme.bodySmall
                              .copyWith(fontSize: 13, color: Colors.black87),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 14, color: Colors.blueGrey[300]),
                            const SizedBox(width: 4),
                            Text(
                              book.publicationYear,
                              style: AppTheme.bodySmall.copyWith(
                                  fontSize: 12, color: Colors.blueGrey[400]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Tambahkan GlassBookCard skeleton
class _GlassBookCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.55),
            Colors.white.withOpacity(0.25)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.18),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Row(
            children: [
              // Cover 3D berdiri placeholder
              Container(
                width: 88,
                height: 124,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              // Details placeholder
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 80,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 60,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}
 