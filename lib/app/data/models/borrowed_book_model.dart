class BorrowedBookModel {
  final String idPeminjaman;
  final String idBuku;
  final String judul;
  final String penulis;
  final String cover;
  final String tanggalPinjam;
  final String tanggalExp;
  final String status;
  final String idUser;
  final String idSekolah;
  final String jenjang;
  final String kategori;
  final String sinopsis;
  final String pdfUrl;

  BorrowedBookModel({
    required this.idPeminjaman,
    required this.idBuku,
    required this.judul,
    required this.penulis,
    required this.cover,
    required this.tanggalPinjam,
    required this.tanggalExp,
    required this.status,
    required this.idUser,
    required this.idSekolah,
    required this.jenjang,
    required this.kategori,
    required this.sinopsis,
    required this.pdfUrl,
  });

  factory BorrowedBookModel.fromJson(Map<String, dynamic> json) {
    return BorrowedBookModel(
      idPeminjaman: json['id_peminjaman'] ?? '',
      idBuku: json['id_buku'] ?? '',
      judul: json['judul'] ?? '',
      penulis: json['penulis'] ?? '',
      cover: json['cover'] ?? '',
      tanggalPinjam: json['tanggal_posting'] ?? '',
      tanggalExp: json['tanggal_exp_peminjaman'] ?? '',
      status: json['status'] ?? '',
      idUser: json['id_user'] ?? '',
      idSekolah: json['id_sekolah'] ?? '',
      jenjang: json['jenjang'] ?? '',
      kategori: json['nama_kategori'] ?? '',
      sinopsis: json['sinopsis'] ?? '',
      pdfUrl: json['pdf_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_peminjaman': idPeminjaman,
      'id_buku': idBuku,
      'judul': judul,
      'penulis': penulis,
      'cover': cover,
      'tanggal_posting': tanggalPinjam,
      'tanggal_exp_peminjaman': tanggalExp,
      'status': status,
      'id_user': idUser,
      'id_sekolah': idSekolah,
      'jenjang': jenjang,
      'nama_kategori': kategori,
      'sinopsis': sinopsis,
      'pdf_url': pdfUrl,
    };
  }
}
