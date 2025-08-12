import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/borrowed_book_model.dart';

class BookBorrowService {
  final String baseUrl = 'http://127.0.0.1:8000/api/v1';

  Future<List<BorrowedBookModel>> getBorrowedBooks(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/book/borrowed?id_user=$userId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List books = data['data']['result'];
        return books.map((e) => BorrowedBookModel.fromJson(e)).toList();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Gagal memuat buku dipinjam');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<Map<String, dynamic>> getBookDetailStatus({
    required String userId,
    required String bookId,
    required String schoolId,
  }) async {
    print('=== DEBUG: Check Book Status ===');
    print('Request URL: $baseUrl/book/details/user');
    print('Parameters:');
    print('- userId: $userId');
    print('- bookId: $bookId');
    print('- schoolId: $schoolId');

    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/book/details/user?id_user=$userId&id_buku=$bookId&id_sekolah=$schoolId',
        ),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Parsed Response Data: $data');

        if (data['status'] == 'Success') {
          final isBorrowed = data['data']['is_borrowed'];
          final isBookmarked = data['data']['is_bookmarked'];
          print('Is Borrowed Data: $isBorrowed');
          print('Is Bookmarked Data: $isBookmarked');

          return {...isBorrowed, ...isBookmarked};
        } else {
          print('Error: ${data['message']}');
          throw Exception(data['message'] ?? 'Gagal mendapatkan status buku');
        }
      } else {
        final error = jsonDecode(response.body);
        print('Error Response: $error');
        throw Exception(error['message'] ?? 'Gagal cek status buku');
      }
    } catch (e) {
      print('Exception: $e');
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<void> borrowBook({
    required String userId,
    required String schoolId,
    required String jenjang,
    required String bookId,
  }) async {
    print('=== DEBUG: Borrow Book ===');
    print('Request URL: $baseUrl/book/borrow');
    print('Parameters:');
    print('- userId: $userId');
    print('- schoolId: $schoolId');
    print('- jenjang: $jenjang');
    print('- bookId: $bookId');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/book/borrow'),
        body: {
          'id_user': userId,
          'id_sekolah': schoolId,
          'jenjang': jenjang,
          'id_buku': bookId,
        },
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode != 200) {
        print('Error Response: $data');
        throw Exception(data['message'] ?? 'Gagal meminjam buku');
      }

      if (data['status'] != 'Success') {
        print('Error: ${data['message']}');
        throw Exception(data['message'] ?? 'Gagal meminjam buku');
      }

      print('Borrow Book Success: ${data['message']}');
    } catch (e) {
      print('Exception: $e');
      if (e.toString().contains('Perpus sekolah tidak ditemukan')) {
        throw Exception(
            'Perpus sekolah tidak ditemukan. Silakan hubungi admin.');
      } else if (e
          .toString()
          .contains('Kamu masih punya buku ini di buku saya')) {
        throw Exception('Anda masih memiliki buku ini di koleksi peminjaman.');
      } else if (e
          .toString()
          .contains('Kuota kamu untuk meminjam buku telah habis')) {
        throw Exception(
            'Kuota peminjaman Anda telah habis. Silakan kembalikan buku yang dipinjam terlebih dahulu.');
      }
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<void> returnBook({
    required String userId,
    required String schoolId,
    required String bookId,
  }) async {
    print('=== Return Book Service Debug ===');
    print('Request URL: $baseUrl/book/return');
    print('Parameters:');
    print('- userId: $userId');
    print('- schoolId: $schoolId');
    print('- bookId: $bookId');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/book/return'),
        body: {
          'id_user': userId,
          'id_sekolah': schoolId,
          'id_buku': bookId,
        },
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode != 200) {
        print('Error Response: $data');
        throw Exception(data['message'] ?? 'Gagal mengembalikan buku');
      }

      if (data['status'] != 'Success') {
        print('Error: ${data['message']}');
        throw Exception(data['message'] ?? 'Gagal mengembalikan buku');
      }

      print('Return Book Success: ${data['message']}');
      print('=== End Return Book Service Debug ===');
    } catch (e) {
      print('Exception: $e');
      print('=== End Return Book Service Debug ===');
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}
