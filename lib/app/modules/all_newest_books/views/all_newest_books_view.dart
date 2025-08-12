import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:palette_generator/palette_generator.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/book_card.dart';
import '../../../data/models/book_model.dart';
import '../controllers/all_newest_books_controller.dart';
import 'dart:math' as math;

class AllNewestBooksView extends GetView<AllNewestBooksController> {
  const AllNewestBooksView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.05),
        elevation: 0,
        title: const Text(
          'Semua Buku Terbaru',
          style: TextStyle(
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
          // Background gradient + floating shapes
          _buildBackground(),
          Obx(() {
            if (controller.isLoading.value && controller.books.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            return RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () => controller.fetchBooks(),
              child: NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scrollInfo) {
                  if (!controller.isLoadingMore.value &&
                      controller.hasMore.value &&
                      scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 200) {
                    controller.fetchBooks(loadMore: true);
                  }
                  return false;
                },
                child: ListView.builder(
                  padding: const EdgeInsets.only(
                      top: 90, left: 16, right: 16, bottom: 24),
                  itemCount: controller.books.length +
                      (controller.hasMore.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.books.length) {
                      // Loader bawah glowing
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primaryColor,
                                  Colors.blueAccent.withOpacity(0.7)
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withOpacity(0.4),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final book = controller.books[index];
                    return _GlassBookCard(
                        book: book, onTap: () {/* TODO: detail */});
                  },
                ),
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

// Cache untuk menyimpan warna dominan
final Map<String, Color> _colorCache = {};

// Function to get dominant color from image with caching
Future<Color> getDominantColor(String imageUrl) async {
  // Check cache first
  if (_colorCache.containsKey(imageUrl)) {
    return _colorCache[imageUrl]!;
  }

  try {
    final PaletteGenerator palette = await PaletteGenerator.fromImageProvider(
      NetworkImage(imageUrl),
      maximumColorCount: 1,
      size: const Size(100, 100), // Reduce image size for faster processing
    );
    final color = palette.dominantColor?.color ?? Colors.black;
    _colorCache[imageUrl] = color; // Store in cache
    return color;
  } catch (e) {
    return Colors.black;
  }
}

class BookCoverWithShadow extends StatefulWidget {
  final String imageUrl;
  final double width;
  final double height;
  final double shadowOffset;
  final double shadowHeight;
  final double shadowRadius;

  const BookCoverWithShadow({
    Key? key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.shadowOffset = 8,
    this.shadowHeight = 14,
    this.shadowRadius = 10,
  }) : super(key: key);

  @override
  State<BookCoverWithShadow> createState() => _BookCoverWithShadowState();
}

class _BookCoverWithShadowState extends State<BookCoverWithShadow> {
  Color? _shadowColor;

  @override
  void initState() {
    super.initState();
    _loadDominantColor();
  }

  Future<void> _loadDominantColor() async {
    final color = await getDominantColor(widget.imageUrl);
    if (mounted && _shadowColor != color) {
      setState(() {
        _shadowColor = color;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width + 22,
      height: widget.height + 20,
      child: Stack(
        children: [
          // Shadow bawah kiri dengan warna yang mengikuti cover
          Positioned(
            left: widget.shadowOffset,
            bottom: 4,
            child: Container(
              width: widget.width - 2,
              height: widget.shadowHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.shadowRadius),
                boxShadow: [
                  BoxShadow(
                    color: (_shadowColor ?? Colors.black).withOpacity(0.15),
                    blurRadius: 15,
                    spreadRadius: 2,
                    offset: const Offset(-2, 4),
                  ),
                ],
              ),
            ),
          ),
          // Shadow tipis di kiri bawah (halaman) dengan warna yang mengikuti cover
          Positioned(
            left: 0,
            bottom: 18,
            child: Container(
              width: 10,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: (_shadowColor ?? Colors.black).withOpacity(0.12),
                    blurRadius: 12,
                    spreadRadius: 1,
                    offset: const Offset(-2, 2),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 15,
            top: 12,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.005)
                ..rotateY(-0.10),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                  topLeft: Radius.circular(2),
                  bottomLeft: Radius.circular(2),
                ),
                child: Image.network(
                  widget.imageUrl,
                  width: widget.width,
                  height: widget.height,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: widget.width,
                      height: widget.height,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                          topLeft: Radius.circular(2),
                          bottomLeft: Radius.circular(2),
                        ),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.grey[400]!),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.broken_image, size: 40),
                ),
              ),
            ),
          ),
          // Efek tebal (halaman) di kiri, lebih jelas
          Positioned(
            left: 14,
            top: 12,
            bottom: 12,
            child: Container(
              width: 14,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.white.withOpacity(0.0),
                    Colors.grey.withOpacity(0.22),
                    Colors.white.withOpacity(0.0),
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
            ),
          ),
          // Layer putih tipis di sisi kiri (tumpukan halaman)
          Positioned(
            left: 6,
            top: 11,
            bottom: 11,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: Color.fromARGB(43, 169, 167, 167).withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            left: 2,
            top: 11,
            bottom: 11,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: Color.fromARGB(43, 169, 167, 167).withOpacity(0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Update the bookStandingCover function to use the new widget
Widget bookStandingCover(String imageUrl,
    {double width = 70,
    double height = 100,
    double? shadowOffset,
    double? shadowHeight,
    double? shadowRadius}) {
  return BookCoverWithShadow(
    imageUrl: imageUrl,
    width: width,
    height: height,
    shadowOffset: shadowOffset ?? width * 0.12,
    shadowHeight: shadowHeight ?? height * 0.12,
    shadowRadius: shadowRadius ?? width * 0.13,
  );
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
                              book.publicationYear ?? '-',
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
 