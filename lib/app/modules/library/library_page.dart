import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/book_borrow_service.dart';
import '../../data/models/borrowed_book_model.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({Key? key}) : super(key: key);

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final AuthService _authService = Get.find<AuthService>();
  final BookBorrowService _bookBorrowService = BookBorrowService();

  List<BorrowedBookModel> _borrowedBooks = [];
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBorrowedBooks();
  }

  Future<void> _loadBorrowedBooks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final userId = _authService.user.value?.usernameSiswa ?? '';
      if (userId.isEmpty) throw Exception('User belum login');
      final books = await _bookBorrowService.getBorrowedBooks(userId);
      setState(() {
        _borrowedBooks = books;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF7B61FF),
      body: Stack(
        children: [
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                    ? Center(
                        child: Text(_errorMessage,
                            style: const TextStyle(color: Colors.white)))
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Library',
                                          style: theme.textTheme.headlineMedium
                                              ?.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 8),
                                      Text(
                                          'Kamu bisa melihat buku yang kamu pinjam disini',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                  color: Colors.white70)),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.settings,
                                        color: Colors.white),
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),

                              // Collections (ambil 2 buku pertama sebagai contoh)
                              if (_borrowedBooks.isNotEmpty) ...[
                                Text('Collections',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: Colors.white)),
                                const SizedBox(height: 16),
                                Container(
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
                                    children:
                                        _borrowedBooks.take(2).map((book) {
                                      return Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Image.network(
                                                book.cover,
                                                width: 80,
                                                height: 110,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(book.judul,
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                            Text('By ${book.penulis}',
                                                style:
                                                    theme.textTheme.bodySmall),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.purple[100],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: const Text('Horror',
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          color:
                                                              Colors.purple)),
                                                ),
                                                const SizedBox(width: 4),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.pink[100],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: const Text('Romantic',
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.pink)),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(height: 32),
                              ],

                              // All Book
                              Text('All Book',
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(color: Colors.white)),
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
                                itemCount: _borrowedBooks.length,
                                itemBuilder: (context, index) {
                                  final book = _borrowedBooks[index];
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Image.network(
                                              book.cover,
                                              height: 120,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(book.judul,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                          Text('By ${book.penulis}',
                                              style: theme.textTheme.bodySmall),
                                          const Spacer(),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.deepPurple[100],
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Text('Sample',
                                                    style: TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            Colors.deepPurple)),
                                              ),
                                              const Spacer(),
                                              // Contoh badge progress
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange[100],
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Text('30%',
                                                    style: TextStyle(
                                                        fontSize: 10,
                                                        color: Colors.orange)),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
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
            color: Color(0xFF6C5CE7),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.40),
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
}
