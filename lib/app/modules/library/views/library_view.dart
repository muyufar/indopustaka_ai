import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme/app_theme.dart';
import '../controllers/library_controller.dart';
import '../../../data/models/book_model.dart';
import '../../../data/models/borrowed_book_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../all_newest_books/views/all_newest_books_view.dart';

class LibraryView extends StatefulWidget {
  const LibraryView({Key? key}) : super(key: key);

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> with WidgetsBindingObserver {
  final controller = Get.find<LibraryController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadBorrowedBooks();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadBorrowedBooks();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final RxInt currentIndex = 1.obs; // Index untuk Library

    // DEBUG LOG
    print(
        '[DEBUG] borrowedBooks count: \\${Get.find<LibraryController>().borrowedBooks.length}');
    if (Get.find<LibraryController>().borrowedBooks.isNotEmpty) {
      print(
          '[DEBUG] First borrowedBook: \\${Get.find<LibraryController>().borrowedBooks[0].toJson()}');
    }

    return Scaffold(
      body: Stack(
        children: [
          // Gradient Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFA732),
                  Color(0xFFff6b35), // tambahkan warna gradasi
                ],
              ),
            ),
          ),

          // SafeArea dan konten lainnya tetap sama
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.borrowedBooks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.book_outlined,
                        size: 80,
                        color: Colors.white.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Your library is empty',
                        style: AppTheme.headingMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Books you add to your library will appear here',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Library',
                                  style: AppTheme.headingMedium.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          // IconButton(
                          //   icon: const Icon(Icons.settings, color: Colors.white),
                          //   onPressed: () {},
                          // ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      // Collections
                      if (controller.borrowedBooks.isNotEmpty) ...[
                        Text('Bookmarked',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        Text(
                          'Kamu telah menandai buku yang ingin kamu baca',
                          style: AppTheme.bodyMedium
                              .copyWith(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        collectionBookCard(controller.borrowedBooks[0]),
                        const SizedBox(height: 32),
                      ],

                      // All Book
                      Text('All Book',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                      Text(
                        'Kamu bisa melihat buku yang kamu pinjam disini',
                        style: AppTheme.bodyMedium
                            .copyWith(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.65,
                        ),
                        itemCount: controller.borrowedBooks.length,
                        itemBuilder: (context, index) {
                          final book = controller.borrowedBooks[index];
                          return borrowedBookCard(book);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: _buildFloatingBottomNavBar(context),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBottomNavBar(BuildContext context) {
    final RxInt currentIndex = 1.obs; // Library index = 1
    final List<IconData> icons = [
      Icons.home_outlined,
      Icons.book_outlined,
      Icons.shopping_cart_outlined,
      Icons.search,
    ];

    return Obx(
      () => Padding(
        padding: const EdgeInsets.only(bottom: 30.0),
        child: Container(
          height: 64,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: Color.fromARGB(255, 255, 255, 255),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color:
                    const Color.fromARGB(255, 235, 235, 235).withOpacity(0.40),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(icons.length, (index) {
              final isActive = currentIndex.value == index;
              return IconButton(
                icon: Icon(
                  icons[index],
                  color: isActive
                      ? Color(0xFFFFA732)
                      : Color(0xFFFFA732).withOpacity(0.5),
                  size: 28,
                ),
                onPressed: () {
                  currentIndex.value = index;
                  if (index == 0) {
                    Get.offAllNamed('/home');
                  } else if (index == 2) {
                    Get.offAllNamed('/market');
                  } else if (index == 3) {
                    Get.offAllNamed('/search');
                  }
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget libraryBookCard(BookModel book) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Card putih (hanya bawah)
        Container(
          margin: const EdgeInsets.only(top: 60), // agar cover nongol di atas
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                10, 60, 10, 10), // top padding = tinggi cover
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Text(
                  book.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'By ${book.author}',
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    book.category,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.deepPurple),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Cover buku 3D di atas card
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Center(
            child: bookStandingCover(
              book.cover,
              width: 110,
              height: 150,
            ),
          ),
        ),
      ],
    );
  }

  Widget collectionBookCard(BorrowedBookModel book) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover buku 3D
          bookStandingCover(book.cover, width: 60, height: 85),
          const SizedBox(width: 16),
          // Detail buku
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.judul,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Text('By ${book.penulis}',
                    style:
                        const TextStyle(fontSize: 13, color: Colors.black54)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _categoryBadge(
                        book.kategori, Colors.purple[100]!, Colors.purple),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: fg),
      ),
    );
  }

  Widget borrowedBookCard(BorrowedBookModel book) {
    return GestureDetector(
      onTap: () async {
        // Navigasi ke halaman shimmer loading detail
        Get.toNamed('/shimmer-borrowed-book-detail', arguments: book);
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 60),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 60, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Text(
                    book.judul,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'By ${book.penulis}',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      book.kategori,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.deepPurple),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Center(
              child: bookStandingCover(
                book.cover,
                width: 110,
                height: 150,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
