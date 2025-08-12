class SchoolModel {
  final String idSekolah;
  final String namaSekolah;
  final String jenjangSekolah;
  final String jenjangElearning;

  SchoolModel({
    required this.idSekolah,
    required this.namaSekolah,
    required this.jenjangSekolah,
    required this.jenjangElearning,
  });

  factory SchoolModel.fromJson(Map<String, dynamic> json) {
    return SchoolModel(
      idSekolah: json['id_sekolah'] ?? '',
      namaSekolah: json['nama_sekolah'] ?? '',
      jenjangSekolah: json['jenjang_sekolah'] ?? '',
      jenjangElearning: json['jenjang_elearning'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sekolah': idSekolah,
      'nama_sekolah': namaSekolah,
      'jenjang_sekolah': jenjangSekolah,
      'jenjang_elearning': jenjangElearning,
    };
  }
}
