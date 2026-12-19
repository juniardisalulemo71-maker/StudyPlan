import 'status_tugas.dart';

class Tugas {
  final String idTugas;
  String judul;
  String deskripsi;
  DateTime deadline;
  String prioritas;
  String idMahasiswa;
  String idMataKuliah;
  String idStatus;

  Tugas({
    required this.idTugas,
    required this.judul,
    required this.deskripsi,
    required this.deadline,
    required this.prioritas,
    required this.idMahasiswa,
    required this.idMataKuliah,
    required this.idStatus,
  });

  void ubahStatus(String statusBaru) {
    if (StatusTugas.semuaStatus.contains(statusBaru)) {
      idStatus = statusBaru;
    }
  }

  int sisaHariDeadline() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(deadline.year, deadline.month, deadline.day);
    return target.difference(today).inDays;
  }

  String? labelPengingatDeadline() {
    if (idStatus == StatusTugas.selesai) return null;
    final sisa = sisaHariDeadline();
    if (sisa < 0) return 'Terlewat';
    if (sisa == 0) return 'Hari Ini';
    if (sisa == 1) return 'H-1';
    return null;
  }

  factory Tugas.fromJson(Map<String, dynamic> json) {
    return Tugas(
      idTugas: (json['idTugas'] ?? json['id_tugas'] ?? '').toString(),
      judul: (json['judul'] ?? '').toString(),
      deskripsi: (json['deskripsi'] ?? '').toString(),
      deadline:
          DateTime.tryParse(json['deadline']?.toString() ?? '') ??
          DateTime.now(),
      prioritas: (json['prioritas'] ?? PrioritasTugas.sedang).toString(),
      idMahasiswa: (json['idMahasiswa'] ?? json['id_mahasiswa'] ?? '')
          .toString(),
      idMataKuliah: (json['idMataKuliah'] ?? json['id_mata_kuliah'] ?? '')
          .toString(),
      idStatus:
          (json['idStatus'] ?? json['id_status'] ?? StatusTugas.belumDikerjakan)
              .toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final d = deadline;
    final formattedDeadline =
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}:'
        '${d.second.toString().padLeft(2, '0')}';

    return {
      'idTugas': idTugas,
      'judul': judul,
      'deskripsi': deskripsi,
      'deadline': formattedDeadline,
      'prioritas': prioritas,
      'idMahasiswa': idMahasiswa,
      'idMataKuliah': idMataKuliah,
      'idStatus': idStatus,
    };
  }
}
