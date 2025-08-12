class BookModel {
  final String id;
  final String title;
  final String author;
  final String cover;
  final double rating;
  final int reviews;
  final String category;
  final String description;
  final bool isTrending;
  final bool isRecommended;
  final int readCount;
  final String publicationYear;
  final String jenjang;
  final String? rawPageCount;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.cover,
    this.rating = 0.0,
    this.reviews = 0,
    required this.category,
    required this.description,
    this.isTrending = false,
    this.isRecommended = false,
    this.readCount = 0,
    required this.publicationYear,
    required this.jenjang,
    this.rawPageCount,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id_buku']?.toString() ?? '',
      title: json['judul']?.toString() ?? '',
      author: json['penulis']?.toString() ?? '',
      cover: json['cover']?.toString() ?? '',
      rating: json['rating']?.toDouble() ?? 0.0,
      reviews: json['reviews'] ?? 0,
      category: json['kategori']?.toString() ?? '',
      description: json['description'] ?? '',
      isTrending: json['is_trending'] ?? false,
      isRecommended: json['is_recommended'] ?? false,
      readCount: json['read_count'] ?? 0,
      publicationYear: json['tahun_terbit']?.toString() ?? '',
      jenjang: json['jenjang']?.toString() ?? '',
      rawPageCount: json['halaman']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_buku': id,
      'judul': title,
      'penulis': author,
      'cover': cover,
      'rating': rating,
      'reviews': reviews,
      'kategori': category,
      'description': description,
      'is_trending': isTrending,
      'is_recommended': isRecommended,
      'read_count': readCount,
      'tahun_terbit': publicationYear,
      'jenjang': jenjang,
      'halaman': rawPageCount,
    };
  }

  String getFormattedPageCount() {
    if (rawPageCount == null || rawPageCount!.isEmpty) return '0';
    final RegExp regExp = RegExp(r'(\d+)');
    final matches = regExp.allMatches(rawPageCount!);
    if (matches.isNotEmpty) {
      return matches.last.group(0) ?? '0';
    }
    return rawPageCount!;
  }

  String getFormattedPublicationYear() {
    return publicationYear;
  }
}
