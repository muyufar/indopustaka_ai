class Buku {
  final String id;
  final String judul;
  final String penulis;
  final String deskripsi;
  final String coverUrl;
  final String? pdfUrl;
  final String kategori;
  final int tahunTerbit;
  final String penerbit;
  final int jumlahHalaman;
  final String isbn;
  final String bahasa;
  final bool tersedia;

  Buku({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.deskripsi,
    required this.coverUrl,
    this.pdfUrl,
    required this.kategori,
    required this.tahunTerbit,
    required this.penerbit,
    required this.jumlahHalaman,
    required this.isbn,
    required this.bahasa,
    required this.tersedia,
  });

  factory Buku.fromJson(Map<String, dynamic> json) {
    // Debug print untuk melihat data yang diterima
    print('PDF URL from API: ${json['pdf_url']}');
    
    return Buku(
      id: json['id']?.toString() ?? '',
      judul: json['judul']?.toString() ?? '',
      penulis: json['penulis']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      coverUrl: json['cover_url']?.toString() ?? '',
      pdfUrl: json['pdf_url']?.toString(),
      kategori: json['kategori']?.toString() ?? '',
      tahunTerbit: int.tryParse(json['tahun_terbit']?.toString() ?? '0') ?? 0,
      penerbit: json['penerbit']?.toString() ?? '',
      jumlahHalaman: int.tryParse(json['jumlah_halaman']?.toString() ?? '0') ?? 0,
      isbn: json['isbn']?.toString() ?? '',
      bahasa: json['bahasa']?.toString() ?? '',
      tersedia: json['tersedia'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'deskripsi': deskripsi,
      'cover_url': coverUrl,
      'pdf_url': pdfUrl,
      'kategori': kategori,
      'tahun_terbit': tahunTerbit,
      'penerbit': penerbit,
      'jumlah_halaman': jumlahHalaman,
      'isbn': isbn,
      'bahasa': bahasa,
      'tersedia': tersedia,
    };
  }
}
