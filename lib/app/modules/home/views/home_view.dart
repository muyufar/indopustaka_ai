import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/book_card.dart';
import '../../../widgets/category_card.dart';
import '../../../widgets/reading_goal_card.dart';
import '../../../widgets/section_header.dart';
import '../controllers/home_controller.dart';
import '../../bookmark/views/bookmark_view.dart';
import '../../bookmark/bindings/bookmark_binding.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  void _navigateToBookmark() {
    try {
      print('\n=== Debug Navigation to Bookmark ===');
      print('1. Starting navigation attempt...');
      print('2. Current route: ${Get.currentRoute}');
      print('3. Available routes: ${Get.routing.current}');
      print(
          '4. Is BookmarkView registered: ${Get.isRegistered<BookmarkView>()}');
      print(
          '5. Is BookmarkBinding registered: ${Get.isRegistered<BookmarkBinding>()}');

      // Try using Get.to with the page directly
      print('6. Attempting to navigate using Get.to...');
      Get.to(
        () => const BookmarkView(),
        binding: BookmarkBinding(),
        transition: Transition.rightToLeft,
        duration: const Duration(milliseconds: 300),
      );

      print('7. Navigation command executed successfully');
    } catch (e, stackTrace) {
      print('\n=== Navigation Error ===');
      print('Error type: ${e.runtimeType}');
      print('Error message: $e');
      print('Stack trace: $stackTrace');
      print('=== End Navigation Error ===\n');
    }
    print('=== End Debug Navigation ===\n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildUserHeader(),
                      _buildKeepReading(),
                      _buildCategories(),
                      _buildTrendingBooks(),
                      _buildReadingGoals(),
                      _buildPopularAuthors(),
                      _buildBookmarkedBooks(),
                      const SizedBox(height: 16),
                      _buildRecommendedBooks(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            }),
          ),
          // Floating Bottom Nav
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildFloatingBottomNavBar(context),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBottomNavBar(BuildContext context) {
    final RxInt currentIndex = 0.obs;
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
            color: Color.fromARGB(255, 245, 160, 48),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.20),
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
                  color:
                      isActive ? Colors.white : Colors.white.withOpacity(0.5),
                  size: 28,
                ),
                onPressed: () {
                  currentIndex.value = index;
                  if (index == 1) {
                    Get.toNamed('/library');
                  } else if (index == 2) {
                    Get.toNamed('/market');
                  } else if (index == 3) {
                    Get.toNamed('/search');
                  }
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildUserHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: controller.navigateToProfileEdit,
            child: CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFFFFA732),
              child: Text(
                controller.userInitials,
                style: AppTheme.headingMedium.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, ${controller.userName}',
                  style: AppTheme.headingSmall,
                ),
                Text(
                  controller.userSchool,
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildKeepReading() {
    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFA732),
            Color(0xFFff6b35),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kamu Hebat',
                  style: AppTheme.headingMedium.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  '50% Completed',
                  style: AppTheme.bodyMedium
                      .copyWith(color: Colors.white.withOpacity(0.8)),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Lanjutkan Membaca',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                image: NetworkImage('https://picsum.photos/200/300'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    // Set of icons that we'll randomly assign to categories
    final List<IconData> categoryIcons = [
      Icons.menu_book,
      Icons.laptop,
      Icons.science,
      Icons.history,
      Icons.calculate,
      Icons.psychology,
      Icons.architecture,
      Icons.agriculture,
      Icons.health_and_safety,
      Icons.spa,
      Icons.eco,
      Icons.bubble_chart,
    ];

    final List<Color> categoryColors = [
      AppTheme.categoryIconBg1,
      AppTheme.categoryIconBg2,
      AppTheme.categoryIconBg3,
      AppTheme.categoryIconBg4,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Kategori',
          showSeeAll: true,
          onSeeAllPressed: () => Get.toNamed(Routes.ALL_CATEGORIES),
        ),
        // const SizedBox(height: 5),
        SizedBox(
          height: 115,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final categories = controller.categories;

            if (categories.isEmpty) {
              return const Center(
                child: Text('Tidak ada kategori tersedia'),
              );
            }

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                int nameValue = 0;
                if (category.namaKategori.isNotEmpty) {
                  nameValue = category.namaKategori.codeUnitAt(0);
                }
                final iconIndex = nameValue % categoryIcons.length;
                final colorIndex = index % categoryColors.length;

                return GestureDetector(
                  onTap: () {
                    final jenjang = controller.userJenjang;
                    Get.toNamed(
                      Routes.CATEGORY_BOOKS,
                      arguments: {
                        'jenjang': jenjang,
                        'category': category.kategoriAvailable.toString(),
                        'categoryName': category.namaKategori,
                      },
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: categoryColors[colorIndex],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            categoryIcons[iconIndex],
                            color: AppTheme.textWhite,
                            size: 35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 70,
                          child: Text(
                            category.namaKategori,
                            style: AppTheme.bodySmall
                                .copyWith(fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTrendingBooks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Buku Terbaru',
          showSeeAll: true,
          onSeeAllPressed: () => Get.toNamed(Routes.ALL_NEWEST_BOOKS),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 270,
          child: Obx(() {
            if (controller.trendingBooks.isEmpty) {
              return const Center(
                child: Text('Tidak ada Buku terbaru saat ini'),
              );
            }

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.trendingBooks.length,
              itemBuilder: (context, index) {
                final book = controller.trendingBooks[index];
                return BookCard(
                  book: book,
                  isHorizontal: false,
                  onTap: () => controller.navigateToBookDetails(book),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildReadingGoals() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Reading Goals',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Obx(() => ReadingGoalCard(readingGoal: controller.readingGoal.value)),
      ],
    );
  }

  Widget _buildPopularAuthors() {
    final List<Map<String, dynamic>> authors = [
      {
        'name': 'Raeni Netty',
        'genre': 'Novel',
        'image': 'https://randomuser.me/api/portraits/women/32.jpg',
      },
      {
        'name': 'RounddiPunddi',
        'genre': 'Novel',
        'image': 'https://randomuser.me/api/portraits/men/32.jpg',
      },
      {
        'name': 'Melissa Carne',
        'genre': 'Fiction',
        'image': 'https://randomuser.me/api/portraits/women/44.jpg',
      },
      {
        'name': 'Red Avivi',
        'genre': 'Novel',
        'image': 'https://randomuser.me/api/portraits/men/45.jpg',
      },
      {
        'name': 'Tim Bennetto',
        'genre': 'Biography',
        'image': 'https://randomuser.me/api/portraits/men/67.jpg',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Popular Authors',
          showSeeAll: true,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 105,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: authors.length,
            itemBuilder: (context, index) {
              final author = authors[index];
              return Container(
                margin: const EdgeInsets.only(right: 16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage(author['image']),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      author['name'],
                      style: AppTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      author['genre'],
                      style: AppTheme.bodySmall.copyWith(
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookmarkedBooks() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Bookmarked',
            showSeeAll: false,
          ),
          const SizedBox(height: 40),
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Layer 2 (paling belakang, paling kecil)
              Positioned(
                top: -32,
                left: 24,
                right: 24,
                child: Container(
                  height: 120 + (controller.bookmarkedBooks.length * 60.0),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(8, 0),
                      ),
                    ],
                  ),
                ),
              ),
              // Layer 1 (tengah, lebih besar dari layer 2)
              Positioned(
                top: -16,
                left: 12,
                right: 12,
                child: Container(
                  height: 120 + (controller.bookmarkedBooks.length * 60.0),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 14,
                        offset: const Offset(15, 0),
                      ),
                    ],
                  ),
                ),
              ),
              // Card utama (paling depan, lebar penuh)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 18,
                      offset: const Offset(8, 0),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Obx(() {
                  if (controller.bookmarkedBooks.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: Text('Tidak ada buku yang di-bookmark'),
                      ),
                    );
                  }

                  return Column(
                    children: controller.bookmarkedBooks.map((book) {
                      return GestureDetector(
                        onTap: _navigateToBookmark,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () =>
                                    controller.navigateToBookDetails(book),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    book.cover,
                                    width: 56,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      book.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Text(
                                      'By ${book.author}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Icon(Icons.remove_red_eye,
                                            size: 18, color: Color(0xFFB388FF)),
                                        const SizedBox(width: 4),
                                        Text(
                                          book.readCount.toString(),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Container(
                                          margin:
                                              const EdgeInsets.only(left: 4),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Color(0xFFB388FF)
                                                .withOpacity(0.2),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            book.category,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFFB388FF),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildRecommendedBooks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Mungkin Kamu Suka',
          showSeeAll: true,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 170,
          child: Obx(() {
            if (controller.recommendedBooks.isEmpty) {
              return const Center(
                child: Text('No recommended books available'),
              );
            }

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.recommendedBooks.length,
              itemBuilder: (context, index) {
                final book = controller.recommendedBooks[index];
                return BookCard(
                  book: book,
                  onTap: () => controller.navigateToBookDetails(book),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
