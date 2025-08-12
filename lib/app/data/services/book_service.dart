import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';
import '../models/category_model.dart';
import 'auth_service.dart';

class BookService extends GetxService {
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<CategoryModel> allCategories = <CategoryModel>[].obs;
  final RxList<BookModel> trendingBooks = <BookModel>[].obs;
  final RxList<BookModel> recommendedBooks = <BookModel>[].obs;
  final RxList<BookModel> allBooks = <BookModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  final AuthService _authService = Get.find<AuthService>();
  AuthService get authService => _authService;

  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  static const String categoryEndpoint = '/book/category/list';
  static const String newestBooksEndpoint = '/book/newest';

  Future<void> getCategories() async {
    isLoading.value = true;
    error.value = '';

    try {
      // Get jenjang from the school data - this is dynamic per school
      final String? jenjang = _authService.school.value?.jenjangSekolah;

      if (jenjang == null || jenjang.isEmpty) {
        print('Warning: No jenjang value available from school data');
        error.value = 'No school data available';
        isLoading.value = false;
        return;
      }

      final String apiUrl = '$baseUrl$categoryEndpoint?jenjang=$jenjang';
      print('Fetching categories for jenjang=$jenjang from: $apiUrl');

      final response = await http.get(Uri.parse(apiUrl));

      print('Category API response status code: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      print('Category API response: ${response.body}');

      if (response.statusCode == 200 && responseData['status'] == 'Success') {
        final List<dynamic> categoriesData = responseData['data']['categories'];
        print(
            'Received ${categoriesData.length} categories from API for jenjang: $jenjang');

        categories.value = categoriesData
            .map((category) => CategoryModel.fromJson(category))
            .toList();

        print('Categories from API:');
        for (var category in categories) {
          print('- ${category.namaKategori}: ${category.totalBuku} books');
        }
      } else {
        error.value = responseData['message'] ?? 'Failed to fetch categories';
        print('API error: ${error.value}');
      }
    } catch (e) {
      error.value = 'Something went wrong. Please try again.';
      print('Exception fetching categories: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAllCategories() async {
    isLoading.value = true;
    error.value = '';

    try {
      // Get jenjang from the school data - this is dynamic per school
      final String? jenjang = _authService.school.value?.jenjangSekolah;

      if (jenjang == null || jenjang.isEmpty) {
        print('Warning: No jenjang value available from school data');
        error.value = 'No school data available';
        isLoading.value = false;
        return;
      }

      final String apiUrl = '$baseUrl$categoryEndpoint?jenjang=$jenjang';
      print('Fetching all categories for jenjang=$jenjang from: $apiUrl');

      final response = await http.get(Uri.parse(apiUrl));

      print('All categories API response status code: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      print('All categories API response: ${response.body}');

      if (response.statusCode == 200 && responseData['status'] == 'Success') {
        final List<dynamic> categoriesData = responseData['data']['categories'];
        print(
            'Received ${categoriesData.length} categories from API for jenjang: $jenjang');

        allCategories.value = categoriesData
            .map((category) => CategoryModel.fromJson(category))
            .toList();

        print('All categories from API:');
        for (var category in allCategories) {
          print('- ${category.namaKategori}: ${category.totalBuku} books');
        }
      } else {
        error.value =
            responseData['message'] ?? 'Failed to fetch all categories';
        print('API error: ${error.value}');
      }
    } catch (e) {
      error.value = 'Something went wrong. Please try again.';
      print('Exception fetching all categories: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Get newest books from API
  Future<void> getTrendingBooks() async {
    isLoading.value = true;
    error.value = '';

    try {
      // Get jenjang from the school data - this is dynamic per school
      final String? jenjang = _authService.school.value?.jenjangSekolah;

      if (jenjang == null || jenjang.isEmpty) {
        print('Warning: No jenjang value available from school data');
        error.value = 'No school data available';
        isLoading.value = false;
        return;
      }

      final url = Uri.parse('$baseUrl$newestBooksEndpoint');
      print('Fetching newest books from: $url');

      final response = await http.get(
        url.replace(queryParameters: {
          'jenjang': jenjang,
          'limit': '5',
          'offset': '0',
        }),
      );

      print('Newest books API response status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['status'] == 'Success') {
          final List<dynamic> booksData = responseData['data']['books'];
          print('Received ${booksData.length} newest books from API');

          trendingBooks.value = booksData.map((book) {
            return BookModel(
              id: book['id_buku'] ?? '',
              title: book['judul'] ?? '',
              author: book['penulis'] ?? '',
              cover:
                  'http://ebookfiles.indopustakaplus.com/indopustakaplus_ags/ip_reguler/pdf_cover/${book['cover']}',
              rating: 4.5, // Default rating since not provided by API
              reviews: 100, // Default reviews since not provided by API
              category: book['kd_kategori']?.toString() ?? '',
              description: book['sinopsis'] ?? '',
              isTrending: true,
              rawPageCount: book['halaman']?.toString(),
              readCount: int.tryParse(book['stok_buku'] ?? '0') ?? 0,
              publicationYear: book['tahun_terbit']?.toString() ?? '',
              jenjang: book['jenjang']?.toString() ?? '',
            );
          }).toList();
        } else {
          error.value =
              responseData['message'] ?? 'Failed to fetch newest books';
          print('API error: ${error.value}');
        }
      } else {
        error.value =
            'Failed to fetch newest books. Status: ${response.statusCode}';
        print('API error: ${error.value}');
      }
    } catch (e) {
      error.value = 'Something went wrong. Please try again.';
      print('Exception fetching newest books: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Sample method to get recommended books
  Future<void> getRecommendedBooks() async {
    // In a real app, this would make an API call to get recommended books
    // For now, we'll just create some sample data
    recommendedBooks.value = [
      BookModel(
        id: '6',
        title: 'It Burning',
        author: 'Stephen King',
        cover: 'https://picsum.photos/200/305',
        rating: 4.7,
        reviews: 145,
        category: 'Fiction',
        description: 'A thrilling novel about a town with dark secrets.',
        isRecommended: true,
        isTrending: false,
        readCount: 0,
        publicationYear: '2020',
        jenjang: 'SMA',
        rawPageCount: '320',
      ),
      BookModel(
        id: '7',
        title: 'The Immortalists',
        author: 'Chloe Benjamin',
        cover: 'https://picsum.photos/200/306',
        rating: 3.8,
        reviews: 79,
        category: 'Fiction',
        description:
            'A novel about four siblings who learn the dates of their deaths.',
        isRecommended: true,
        isTrending: false,
        readCount: 0,
        publicationYear: '2018',
        jenjang: 'SMA',
        rawPageCount: '350',
      ),
      BookModel(
        id: '8',
        title: 'Olive, Again',
        author: 'Elizabeth Strout',
        cover: 'https://picsum.photos/200/307',
        rating: 4.3,
        reviews: 102,
        category: 'Fiction',
        description: 'A sequel to the Pulitzer Prize-winning Olive Kitteridge.',
        isRecommended: true,
        isTrending: false,
        readCount: 0,
        publicationYear: '2019',
        jenjang: 'SMA',
        rawPageCount: '400',
      ),
      BookModel(
        id: '9',
        title: 'How Much of These Hills Is Gold',
        author: 'C Pam Zhang',
        cover: 'https://picsum.photos/200/308',
        rating: 4.1,
        reviews: 67,
        category: 'Fiction',
        description:
            'A story of two orphaned siblings on the American frontier.',
        isRecommended: true,
        isTrending: false,
        readCount: 0,
        publicationYear: '2021',
        jenjang: 'SMA',
        rawPageCount: '280',
      ),
      BookModel(
        id: '10',
        title: 'Love in the Time of Cholera',
        author: 'Gabriel García Márquez',
        cover: 'https://picsum.photos/200/309',
        rating: 4.9,
        reviews: 210,
        category: 'Fiction',
        description: 'A love story that spans more than 50 years.',
        isRecommended: true,
        isTrending: false,
        readCount: 0,
        publicationYear: '1985',
        jenjang: 'SMA',
        rawPageCount: '368',
      ),
    ];
  }

  // Sample method to get all books
  Future<void> getAllBooks() async {
    // In a real app, this would make an API call to get all books
    // For now, we'll just create some sample data by combining trending and recommended books
    await getTrendingBooks();
    await getRecommendedBooks();

    allBooks.value = [
      ...trendingBooks,
      ...recommendedBooks,
      BookModel(
        id: '11',
        title: 'The Searcher',
        author: 'Tana French',
        cover: 'https://picsum.photos/200/310',
        rating: 4.2,
        reviews: 88,
        category: 'Mystery',
        description:
            'A retired detective gets drawn into a mystery in a small Irish town.',
        isRecommended: false,
        isTrending: false,
        readCount: 0,
        publicationYear: '2020',
        jenjang: 'SMA',
        rawPageCount: '350',
      ),
      BookModel(
        id: '12',
        title: 'The Penguin Book of Italian Short Stories',
        author: 'Jhumpa Lahiri',
        cover: 'https://picsum.photos/200/311',
        rating: 4.0,
        reviews: 55,
        category: 'Short Stories',
        description: 'A collection of Italian short stories.',
        isRecommended: false,
        isTrending: false,
        readCount: 0,
        publicationYear: '2019',
        jenjang: 'SMA',
        rawPageCount: '420',
      ),
      BookModel(
        id: '13',
        title: 'The Most Fun We Ever Had',
        author: 'Claire Lombardo',
        cover: 'https://picsum.photos/200/312',
        rating: 3.9,
        reviews: 72,
        category: 'Fiction',
        description: 'A multigenerational novel about four sisters.',
        isRecommended: false,
        isTrending: false,
        readCount: 0,
        publicationYear: '2019',
        jenjang: 'SMA',
        rawPageCount: '480',
      ),
      BookModel(
        id: '14',
        title: 'Just Mercy',
        author: 'Bryan Stevenson',
        cover: 'https://picsum.photos/200/313',
        rating: 4.8,
        reviews: 185,
        category: 'Non-Fiction',
        description: 'A memoir about fighting for justice in the legal system.',
        isRecommended: false,
        isTrending: false,
        readCount: 0,
        publicationYear: '2014',
        jenjang: 'SMA',
        rawPageCount: '350',
      ),
      BookModel(
        id: '15',
        title: 'Homegoing',
        author: 'Yaa Gyasi',
        cover: 'https://picsum.photos/200/314',
        rating: 4.6,
        reviews: 134,
        category: 'Fiction',
        description:
            'A novel that follows the descendants of two half-sisters born in Ghana.',
        isRecommended: false,
        isTrending: false,
        readCount: 0,
        publicationYear: '2016',
        jenjang: 'SMA',
        rawPageCount: '320',
      ),
    ];
  }

  // Method to search books by title or author
  List<BookModel> searchBooks(String query) {
    if (query.isEmpty) return [];
    query = query.toLowerCase();
    return allBooks.where((book) {
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
    }).toList();
  }

  // Fetch newest books with limit and offset (for infinite scroll)
  Future<List<BookModel>> fetchNewestBooks(
      {required int limit, required int offset}) async {
    final String? jenjang = _authService.school.value?.jenjangSekolah;
    if (jenjang == null || jenjang.isEmpty) {
      return [];
    }
    final url =
        Uri.parse('$baseUrl$newestBooksEndpoint').replace(queryParameters: {
      'jenjang': jenjang,
      'limit': limit.toString(),
      'offset': offset.toString(),
    });
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      if (responseData['status'] == 'Success') {
        final List<dynamic> booksData = responseData['data']['books'];
        return booksData
            .map((book) => BookModel(
                  id: book['id_buku'] ?? '',
                  title: book['judul'] ?? '',
                  author: book['penulis'] ?? '',
                  cover:
                      'http://ebookfiles.indopustakaplus.com/indopustakaplus_ags/ip_reguler/pdf_cover/${book['cover']}',
                  rating: 4.5,
                  reviews: 100,
                  category: book['kd_kategori']?.toString() ?? '',
                  description: book['sinopsis'] ?? '',
                  isTrending: true,
                  rawPageCount: book['halaman']?.toString(),
                  readCount: int.tryParse(book['stok_buku'] ?? '0') ?? 0,
                  publicationYear: book['tahun_terbit']?.toString() ?? '',
                  jenjang: book['jenjang']?.toString() ?? '',
                ))
            .toList();
      }
    }
    return [];
  }

  // Fetch books by category
  Future<List<BookModel>> fetchBooksByCategory({
    required String jenjang,
    required String category,
    int page = 1,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/book/category').replace(queryParameters: {
        'jenjang': jenjang,
        'category': category,
        'page': page.toString(),
      });

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'Success') {
          final List<dynamic> booksData = responseData['data']['books'];
          return booksData
              .map((book) => BookModel(
                    id: book['id_buku'] ?? '',
                    title: book['judul'] ?? '',
                    author: book['penulis'] ?? '',
                    cover: book['cover'] ?? '',
                    rating: 4.5,
                    reviews: 100,
                    category: book['kd_kategori']?.toString() ?? '',
                    description: book['sinopsis'] ?? '',
                    isTrending: false,
                    rawPageCount: book['halaman']?.toString(),
                    readCount: int.tryParse(book['stok_buku'] ?? '0') ?? 0,
                    publicationYear: book['tahun_terbit']?.toString() ?? '',
                    jenjang: book['jenjang']?.toString() ?? '',
                  ))
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching books by category: $e');
      return [];
    }
  }
}
