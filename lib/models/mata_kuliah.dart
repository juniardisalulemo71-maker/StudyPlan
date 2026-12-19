class MataKuliah {
  final String idMataKuliah;
  final String namaMataKuliah;
  final String dosen;

  const MataKuliah({
    required this.idMataKuliah,
    required this.namaMataKuliah,
    required this.dosen,
  });

  factory MataKuliah.fromJson(Map<String, dynamic> json) {
    return MataKuliah(
      idMataKuliah: (json['idMataKuliah'] ?? json['id_mata_kuliah'] ?? '')
          .toString(),
      namaMataKuliah: (json['namaMataKuliah'] ?? json['nama_mata_kuliah'] ?? '')
          .toString(),
      dosen: (json['dosen'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMataKuliah': idMataKuliah,
      'namaMataKuliah': namaMataKuliah,
      'dosen': dosen,
    };
  }
}
