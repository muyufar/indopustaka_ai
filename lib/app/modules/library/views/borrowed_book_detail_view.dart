import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:palette_generator/palette_generator.dart';
import '../../../data/models/borrowed_book_model.dart';
import '../../../data/services/book_borrow_service.dart';
import '../../../data/services/auth_service.dart';
import '../controllers/library_controller.dart';

class BorrowedBookDetailView extends StatefulWidget {
  const BorrowedBookDetailView({Key? key}) : super(key: key);

  @override
  State<BorrowedBookDetailView> createState() => _BorrowedBookDetailViewState();
}

class _BorrowedBookDetailViewState extends State<BorrowedBookDetailView> {
  Color? dominantColor;
  bool isLoading = true;
  bool _navigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_navigated) {
      _navigated = true;
      _prepareAndNavigate();
    }
  }

  Future<void> _prepareAndNavigate() async {
    final BorrowedBookModel book = Get.arguments as BorrowedBookModel;
    // Preload cover image
    await precacheImage(NetworkImage(book.cover), context);
    // Simulasi loading shimmer 200ms
    await Future.delayed(const Duration(milliseconds: 200));
    // Navigasi ke halaman detail buku
    Get.offNamed('/borrowed-book-detail', arguments: book);
  }

  @override
  void initState() {
    super.initState();
    _updatePalette();
    // Simulasi loading shimmer 900ms
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => isLoading = false);
    });
  }

  Future<void> _updatePalette() async {
    final BorrowedBookModel book = Get.arguments as BorrowedBookModel;
    final PaletteGenerator palette = await PaletteGenerator.fromImageProvider(
      NetworkImage(book.cover),
      size: const Size(200, 300),
      maximumColorCount: 8,
    );
    setState(() {
      dominantColor =
          palette.dominantColor?.color ?? Colors.deepPurple.shade200;
    });
  }

  Future<void> _returnBook(BorrowedBookModel book) async {
    try {
      print('=== Return Book Debug Log ===');
      print('Book Data:');
      print('- Book ID: ${book.idBuku}');
      print('- Book Title: ${book.judul}');

      // Ambil data user dan sekolah dari AuthService
      final authService = Get.find<AuthService>();
      final userId = authService.user.value?.usernameSiswa ?? '';
      final schoolId = authService.school.value?.idSekolah ?? '';

      print('User Data:');
      print('- Username: ${authService.user.value?.usernameSiswa}');
      print('- Nama: ${authService.user.value?.namaSiswa}');
      print('- School ID: ${authService.school.value?.idSekolah}');
      print('- School Name: ${authService.school.value?.namaSekolah}');

      if (userId.isEmpty || schoolId.isEmpty) {
        throw Exception('Data user tidak lengkap. Silakan login ulang.');
      }

      // Tampilkan loading dialog
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(),
        ),
        barrierDismissible: false,
      );
      print('Loading dialog shown');

      // Panggil service untuk mengembalikan buku
      print('Calling returnBook service...');
      final bookBorrowService = BookBorrowService();
      await bookBorrowService.returnBook(
        userId: userId,
        schoolId: schoolId,
        bookId: book.idBuku,
      );
      print('Return book service called successfully');

      // Tutup loading dialog
      Get.back();
      print('Loading dialog closed');

      // Tampilkan popup konfirmasi
      await Get.dialog(
        AlertDialog(
          title: const Text('Berhasil'),
          content: const Text('Buku berhasil dikembalikan'),
          actions: [
            TextButton(
              onPressed: () async {
                Get.back(); // Tutup dialog
                Get.until((route) =>
                    route.settings.name ==
                    '/library'); // Kembali ke halaman library

                // Refresh data library
                final libraryController = Get.find<LibraryController>();
                await libraryController.loadBorrowedBooks();
                print('Library data refreshed');
              },
              child: const Text('OK'),
            ),
          ],
        ),
        barrierDismissible: false,
      );
      print('Success dialog shown and closed');

      print('=== End Return Book Debug Log ===');
    } catch (e, stackTrace) {
      print('=== Return Book Error ===');
      print('Error: $e');
      print('Stack trace: $stackTrace');

      // Tutup loading dialog
      Get.back();
      print('Loading dialog closed after error');

      // Tampilkan snackbar error
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print('Error snackbar shown');
      print('=== End Return Book Error ===');
    }
  }

  @override
  Widget build(BuildContext context) {
    final BorrowedBookModel book = Get.arguments as BorrowedBookModel;
    final size = MediaQuery.of(context).size;
    if (isLoading || dominantColor == null) {
      // Shimmer loading effect
      return Scaffold(
        backgroundColor: Colors.white,
        body: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              Center(
                child: Container(
                  width: 140,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: 180,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: 120,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: 220,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                width: size.width * 0.85,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
              const Spacer(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Stack(
        children: [
          // Background gradient blur
          Container(
            height: size.height * 0.85,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(book.cover),
                fit: BoxFit.cover,
                opacity: 0.8,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                color: Colors.black.withOpacity(0.15),
              ),
            ),
          ),
          // Konten utama
          SingleChildScrollView(
            child: Column(
              children: [
                // Header cover + tombol kembali & share
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: size.height * 0.38,
                      alignment: Alignment.center,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Shadow dinamis
                          if (dominantColor != null)
                            Container(
                              height: size.height * 0.32 + 32,
                              width: size.height * 0.22 + 32,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: dominantColor!.withOpacity(0.45),
                                    blurRadius: 48,
                                    spreadRadius: 8,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                            ),
                          bookStandingCover(book.cover,
                              width: 160, height: 230, shadowOffset: 10),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 40,
                      left: 16,
                      child: CircleAvatar(
                        backgroundColor: Colors.black.withOpacity(0.3),
                        child: IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Get.back(),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 40,
                      right: 16,
                      child: CircleAvatar(
                        backgroundColor: Colors.black.withOpacity(0.3),
                        child: IconButton(
                          icon: const Icon(Icons.share, color: Colors.white),
                          onPressed: () {
                            // TODO: Implement share
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                // Judul & Penulis
                Text(
                  book.judul,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                Text(
                  'By ${book.penulis}',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                // Statistik
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatItem(
                        label: 'Reads',
                        value: '-',
                      ),
                      Container(
                        height: 32,
                        width: 1,
                        color: Colors.white.withOpacity(0.18),
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      _StatItem(label: 'Rating', value: '-'),
                      Container(
                        height: 32,
                        width: 1,
                        color: Colors.white.withOpacity(0.18),
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      _StatItem(label: 'Review', value: '-'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                // Card info
                Container(
                  width: double.infinity,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      const Text('Katergori',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        book.kategori,
                        style: const TextStyle(
                            fontSize: 14, color: Colors.black87),
                      ),
                      const SizedBox(height: 18),
                      const Text('Deskripsi',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        book.sinopsis.isNotEmpty ? book.sinopsis : '-',
                        style: const TextStyle(
                            fontSize: 14, color: Colors.black54),
                      ),
                      const SizedBox(height: 80), // Untuk space tombol bawah
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Bottom bar tombol
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (book.pdfUrl.isNotEmpty) {
                          Get.toNamed('/pdf-viewer', arguments: book.pdfUrl);
                        } else {
                          Get.snackbar('Error', 'File buku tidak tersedia');
                        }
                      },
                      icon: const Icon(Icons.menu_book),
                      label: const Text('Mulai Membaca'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _returnBook(book),
                      icon: const Icon(Icons.restore),
                      label: const Text('Kembalikan Buku'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.deepPurple,
                        side: const BorderSide(color: Colors.deepPurple),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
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
            left: 0,
            top: 8,
            bottom: 4,
            child: Container(
              width: 65,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(9),
                  bottomLeft: Radius.circular(9),
                ),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.white.withOpacity(0.30),
                    Colors.grey.withOpacity(0.10),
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
            top: 8,
            bottom: 4,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: const Color.fromARGB(43, 169, 167, 167).withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            left: 2,
            top: 9,
            bottom: 6,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: const Color.fromARGB(43, 169, 167, 167).withOpacity(0.4),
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
