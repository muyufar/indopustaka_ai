class UserModel {
  final String usernameSiswa;
  final String kdSekolah;
  final String namaSiswa;
  final String gambarProfil;
  final String passwordSiswa;

  UserModel({
    required this.usernameSiswa,
    required this.kdSekolah,
    required this.namaSiswa,
    required this.gambarProfil,
    required this.passwordSiswa,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      usernameSiswa: json['username_siswa'] ?? '',
      kdSekolah: json['kd_sekolah'] ?? '',
      namaSiswa: json['nama_siswa'] ?? '',
      gambarProfil: json['gambar_profil'] ?? 'default.png',
      passwordSiswa: json['password_siswa'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username_siswa': usernameSiswa,
      'kd_sekolah': kdSekolah,
      'nama_siswa': namaSiswa,
      'gambar_profil': gambarProfil,
      'password_siswa': passwordSiswa,
    };
  }
}
