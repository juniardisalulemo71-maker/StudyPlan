import 'package:flutter/material.dart';

import '../database/database.dart';
import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';
import '../services/tugas_service.dart';
import '../widgets/app_sidebar.dart';
import 'detail_tugas_page.dart';
import 'kanban_board_page.dart';
import 'login_page.dart';
import 'profil_page.dart';
import 'tambah_tugas_page.dart';

class DashboardPage extends StatefulWidget {
  final Mahasiswa mahasiswa;

  const DashboardPage({super.key, required this.mahasiswa});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TugasService _tugasService = TugasService();

  late Mahasiswa _mahasiswa;
  MenuNavigasi _menuAktif = MenuNavigasi.dashboard;
  Tugas? _tugasDipilih;
  Tugas? _tugasDiedit;

  List<MataKuliah> _daftarMk = List<MataKuliah>.from(
    LocalDatabase.daftarMataKuliah,
  );
  List<Tugas> _semuaTugas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _mahasiswa = widget.mahasiswa;
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _isLoading = true);
    final mkList = await _tugasService.fetchMataKuliah();
    final tugasList = await _tugasService.fetchTugas(_mahasiswa.idMahasiswa);

    if (!mounted) return;
    setState(() {
      if (mkList.isNotEmpty) {
        _daftarMk = mkList;
      }
      _semuaTugas = tugasList;
      _isLoading = false;
    });
  }

  void _tampilkanPesan(String pesan, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade700,
      ),
    );
  }

  MataKuliah _cariMk(String idMk) {
    return _daftarMk.firstWhere(
      (mk) => mk.idMataKuliah == idMk,
      orElse: () => const MataKuliah(
        idMataKuliah: '-',
        namaMataKuliah: 'Umum',
        dosen: '-',
      ),
    );
  }

  Color _warnaKolom(String status) {
    switch (status) {
      case StatusTugas.belumDikerjakan:
        return Colors.red.shade600;
      case StatusTugas.sedangDikerjakan:
        return Colors.amber.shade700;
      default:
        return Colors.green.shade600;
    }
  }

  String _generateIdTugasBaru() {
    final suffix = DateTime.now().millisecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    return 'TGS-$suffix';
  }

  Future<void> _simpanHasilTugas(Tugas hasil, {required bool isEdit}) async {
    final sukses = isEdit
        ? await _tugasService.updateTugas(hasil)
        : await _tugasService.tambahTugas(hasil);

    if (!mounted) return;

    if (!sukses) {
      _tampilkanPesan(
        isEdit
            ? 'Gagal memperbarui tugas ke database.'
            : 'Gagal menyimpan tugas ke database.',
        isError: true,
      );
      return;
    }

    setState(() {
      if (isEdit) {
        final idx = _semuaTugas.indexWhere((t) => t.idTugas == hasil.idTugas);
        if (idx != -1) {
          _semuaTugas[idx] = hasil;
        }
      } else {
        _semuaTugas.add(hasil);
      }
      _tugasDiedit = null;
      if (_tugasDipilih?.idTugas == hasil.idTugas) {
        _tugasDipilih = hasil;
      }
    });

    _tampilkanPesan(
      isEdit
          ? 'Tugas berhasil diperbarui di database.'
          : 'Tugas berhasil disimpan ke database.',
    );
  }

  Future<void> _bukaFormTambah({Tugas? tugasEdit}) async {
    final hasil = await showDialog<Tugas>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFFF8FAFC),
        insetPadding: const EdgeInsets.all(20),
        child: TambahTugasPage(
          daftarMk: _daftarMk,
          idMahasiswa: _mahasiswa.idMahasiswa,
          idTugasBaru: _generateIdTugasBaru(),
          tugasEdit: tugasEdit,
        ),
      ),
    );

    if (hasil != null) {
      await _simpanHasilTugas(hasil, isEdit: tugasEdit != null);
    }
  }

  Future<void> _ubahStatusTugas(Tugas tugas, String statusBaru) async {
    final statusLama = tugas.idStatus;
    if (statusLama == statusBaru) return;

    setState(() => tugas.ubahStatus(statusBaru));

    final sukses = await _tugasService.updateTugas(tugas);
    if (!mounted) return;

    if (!sukses) {
      setState(() => tugas.ubahStatus(statusLama));
      _tampilkanPesan(
        'Gagal mengubah status tugas di database.',
        isError: true,
      );
    }
  }

  Future<void> _hapusTugas(Tugas tugas) async {
    final sukses = await _tugasService.hapusTugas(tugas.idTugas);
    if (!mounted) return;

    if (!sukses) {
      _tampilkanPesan('Gagal menghapus tugas dari database.', isError: true);
      return;
    }

    setState(() {
      _semuaTugas.removeWhere((t) => t.idTugas == tugas.idTugas);
      if (_tugasDipilih?.idTugas == tugas.idTugas) {
        _tugasDipilih = null;
      }
    });

    _tampilkanPesan('Tugas berhasil dihapus dari database.');
  }

  Widget _kontenUtama() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_tugasDipilih != null) {
      final t = _tugasDipilih!;
      return DetailTugasPage(
        tugas: t,
        mataKuliah: _cariMk(t.idMataKuliah),
        onEdit: () => _bukaFormTambah(tugasEdit: t),
        onHapus: () => _hapusTugas(t),
        onKembali: () => setState(() => _tugasDipilih = null),
      );
    }

    switch (_menuAktif) {
      case MenuNavigasi.kanban:
        return KanbanBoardPage(
          daftarTugas: _semuaTugas,
          cariMk: _cariMk,
          onBukaDetail: (t) => setState(() => _tugasDipilih = t),
          onUbahStatus: (t, baru) => _ubahStatusTugas(t, baru),
        );
      case MenuNavigasi.tambahTugas:
        return TambahTugasPage(
          daftarMk: _daftarMk,
          idMahasiswa: _mahasiswa.idMahasiswa,
          idTugasBaru: _generateIdTugasBaru(),
          tugasEdit: _tugasDiedit,
          onSimpanCallback: (hasil) async {
            await _simpanHasilTugas(hasil, isEdit: _tugasDiedit != null);
            if (!mounted) return;
            setState(() => _menuAktif = MenuNavigasi.dashboard);
          },
          onBatalCallback: () =>
              setState(() => _menuAktif = MenuNavigasi.dashboard),
        );
      case MenuNavigasi.profil:
        return ProfilPage(
          mahasiswa: _mahasiswa,
          onSimpanProfil: (updated) => setState(() => _mahasiswa = updated),
        );
      case MenuNavigasi.dashboard:
        return _halamanDashboard();
    }
  }

  Widget _halamanDashboard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Halo, ${_mahasiswa.nama}!',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _bukaFormTambah(),
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Tambah Tugas',
                  style: TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: StatusTugas.semuaStatus.map((status) {
                final items = _semuaTugas
                    .where((t) => t.idStatus == status)
                    .toList();
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: _warnaKolom(status),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.builder(
                            itemCount: items.length,
                            itemBuilder: (ctx, idx) {
                              final t = items[idx];
                              final tgl =
                                  '${t.deadline.day.toString().padLeft(2, '0')}/${t.deadline.month.toString().padLeft(2, '0')}/${t.deadline.year}';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _tugasDipilih = t),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.judul,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Deadline: $tgl',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          AppSidebar(
            aktif: _menuAktif,
            onPilihMenu: (menu) {
              setState(() {
                _tugasDipilih = null;
                _menuAktif = menu;
              });
            },
            onLogout: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
          Expanded(child: _kontenUtama()),
        ],
      ),
    );
  }
}
