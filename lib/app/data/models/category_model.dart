class CategoryModel {
  final int kategoriAvailable;
  final String namaKategori;
  final int totalBuku;

  CategoryModel({
    required this.kategoriAvailable,
    required this.namaKategori,
    required this.totalBuku,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      kategoriAvailable: json['kategori_available'] ?? 0,
      namaKategori: json['nama_kategori'] ?? '',
      totalBuku: json['total_buku'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kategori_available': kategoriAvailable,
      'nama_kategori': namaKategori,
      'total_buku': totalBuku,
    };
  }
}
