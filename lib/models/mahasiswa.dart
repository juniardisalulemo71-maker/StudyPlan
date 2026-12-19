class Mahasiswa {
  final String idMahasiswa;
  String nama;
  String email;
  String password;
  String prodi;

  Mahasiswa({
    required this.idMahasiswa,
    required this.nama,
    required this.email,
    required this.password,
    this.prodi = 'Informatika',
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    return Mahasiswa(
      idMahasiswa: json['idMahasiswa']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      prodi: json['prodi']?.toString() ?? 'Informatika',
    );
  }

  Map<String, dynamic> toJson() => {
    'idMahasiswa': idMahasiswa,
    'nama': nama,
    'email': email,
    'password': password,
    'prodi': prodi,
  };
}
