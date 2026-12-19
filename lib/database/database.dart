import '../models/mata_kuliah.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';

class LocalDatabase {
  static const List<MataKuliah> daftarMataKuliah = [
    MataKuliah(
      idMataKuliah: 'MK-001',
      namaMataKuliah: 'Rekayasa Perangkat Lunak',
      dosen: 'Dosen RPL',
    ),
    MataKuliah(
      idMataKuliah: 'MK-002',
      namaMataKuliah: 'Pemrograman Mobile',
      dosen: 'Dosen Mobile',
    ),
    MataKuliah(
      idMataKuliah: 'MK-003',
      namaMataKuliah: 'Pemrograman Jaringan',
      dosen: 'Dosen Jaringan',
    ),
    MataKuliah(
      idMataKuliah: 'MK-004',
      namaMataKuliah: 'Basis Data',
      dosen: 'Dosen Basis Data',
    ),
  ];

  static List<Tugas> initialTugas(String idMahasiswa) {
    final now = DateTime.now();
    return [
      Tugas(
        idTugas: 'TGS-001',
        judul: 'Desain UI Kanban Board',
        deskripsi: 'Membuat tampilan dashboard dan board dengan Flutter.',
        deadline: now.add(const Duration(days: 1)),
        prioritas: PrioritasTugas.tinggi,
        idMahasiswa: idMahasiswa,
        idMataKuliah: 'MK-001',
        idStatus: StatusTugas.sedangDikerjakan,
      ),
      Tugas(
        idTugas: 'TGS-002',
        judul: 'Rancang Skema MySQL',
        deskripsi: 'Membuat tabel mahasiswa, mata_kuliah, dan tugas.',
        deadline: now.add(const Duration(days: 3)),
        prioritas: PrioritasTugas.sedang,
        idMahasiswa: idMahasiswa,
        idMataKuliah: 'MK-004',
        idStatus: StatusTugas.belumDikerjakan,
      ),
      Tugas(
        idTugas: 'TGS-003',
        judul: 'Setup Proyek Flutter',
        deskripsi: 'Membuat struktur folder modular di dalam lib/.',
        deadline: now.subtract(const Duration(days: 1)),
        prioritas: PrioritasTugas.rendah,
        idMahasiswa: idMahasiswa,
        idMataKuliah: 'MK-002',
        idStatus: StatusTugas.selesai,
      ),
    ];
  }
}
