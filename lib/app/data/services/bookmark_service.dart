import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/book_model.dart';

class BookmarkService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  BookmarkService();

  Future<bool> toggleBookmark({
    required String idUser,
    required String idSekolah,
    required String idBuku,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/book/bookmark/settings'),
      body: {
        'id_user': idUser,
        'id_sekolah': idSekolah,
        'id_buku': idBuku,
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['status'] == 'Success') {
      return data['message'].toString().toLowerCase().contains('ditambahkan');
    } else {
      throw Exception(data['message'] ?? 'Gagal bookmark');
    }
  }

  Future<List<BookModel>> getBookmarkBooksByUser(String userId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/book/bookmark'),
      body: {'id_user': userId},
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['status'] == 'Success') {
      final List books = data['data']['books'];
      return books.map((e) => BookModel.fromJson(e)).toList();
    } else {
      throw Exception(data['message'] ?? 'Gagal memuat buku bookmark');
    }
  }
}
