import 'package:flutter/material.dart';

import '../models/mata_kuliah.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';

class TambahTugasPage extends StatefulWidget {
  final List<MataKuliah> daftarMk;
  final String idMahasiswa;
  final String idTugasBaru;
  final Tugas? tugasEdit;
  final ValueChanged<Tugas>? onSimpanCallback;
  final VoidCallback? onBatalCallback;

  const TambahTugasPage({
    super.key,
    required this.daftarMk,
    required this.idMahasiswa,
    required this.idTugasBaru,
    this.tugasEdit,
    this.onSimpanCallback,
    this.onBatalCallback,
  });

  @override
  State<TambahTugasPage> createState() => _TambahTugasPageState();
}

class _TambahTugasPageState extends State<TambahTugasPage> {
  late final TextEditingController _judulController;
  late final TextEditingController _deskripsiController;
  late String _mkTerpilih;
  late String _prioritasTerpilih;
  late String _statusTerpilih;
  late DateTime _deadlineTerpilih;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(
      text: widget.tugasEdit?.judul ?? '',
    );
    _deskripsiController = TextEditingController(
      text: widget.tugasEdit?.deskripsi ?? '',
    );
    _mkTerpilih =
        widget.tugasEdit?.idMataKuliah ?? widget.daftarMk.first.idMataKuliah;
    _prioritasTerpilih = widget.tugasEdit?.prioritas ?? PrioritasTugas.sedang;
    _statusTerpilih = widget.tugasEdit?.idStatus ?? StatusTugas.belumDikerjakan;
    _deadlineTerpilih =
        widget.tugasEdit?.deadline ??
        DateTime.now().add(const Duration(days: 2));
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadlineTerpilih,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _deadlineTerpilih = picked);
    }
  }

  void _simpan() {
    final judul = _judulController.text.trim();
    if (judul.isEmpty) {
      setState(() => _errorText = 'Nama tugas wajib diisi.');
      return;
    }

    final Tugas hasil;
    if (widget.tugasEdit == null) {
      hasil = Tugas(
        idTugas: widget.idTugasBaru,
        judul: judul,
        deskripsi: _deskripsiController.text.trim(),
        deadline: _deadlineTerpilih,
        prioritas: _prioritasTerpilih,
        idMahasiswa: widget.idMahasiswa,
        idMataKuliah: _mkTerpilih,
        idStatus: _statusTerpilih,
      );
    } else {
      widget.tugasEdit!.judul = judul;
      widget.tugasEdit!.deskripsi = _deskripsiController.text.trim();
      widget.tugasEdit!.idMataKuliah = _mkTerpilih;
      widget.tugasEdit!.prioritas = _prioritasTerpilih;
      widget.tugasEdit!.deadline = _deadlineTerpilih;
      widget.tugasEdit!.ubahStatus(_statusTerpilih);
      hasil = widget.tugasEdit!;
    }

    if (widget.onSimpanCallback != null) {
      widget.onSimpanCallback!(hasil);
    } else {
      Navigator.pop(context, hasil);
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tglFormat =
        '${_deadlineTerpilih.day.toString().padLeft(2, '0')}/${_deadlineTerpilih.month.toString().padLeft(2, '0')}/${_deadlineTerpilih.year}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.tugasEdit == null
                          ? 'Tambah Tugas Baru'
                          : 'Ubah Tugas',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          widget.onBatalCallback ??
                          () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.close,
                        size: 20,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _label('Nama tugas'),
                TextField(
                  controller: _judulController,
                  decoration: _deco('Masukkan nama tugas'),
                ),
                const SizedBox(height: 14),
                _label('Deskripsi'),
                TextField(
                  controller: _deskripsiController,
                  maxLines: 2,
                  decoration: _deco('Masukkan deskripsi tugas'),
                ),
                const SizedBox(height: 14),
                _label('Mata kuliah'),
                DropdownButtonFormField<String>(
                  initialValue: _mkTerpilih,
                  decoration: _deco(''),
                  items: widget.daftarMk
                      .map(
                        (mk) => DropdownMenuItem(
                          value: mk.idMataKuliah,
                          child: Text(
                            mk.namaMataKuliah,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _mkTerpilih = val);
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Deadline'),
                          InkWell(
                            onTap: _pilihTanggal,
                            child: InputDecorator(
                              decoration: _deco(''),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    tglFormat,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Prioritas'),
                          DropdownButtonFormField<String>(
                            initialValue: _prioritasTerpilih,
                            decoration: _deco(''),
                            items: PrioritasTugas.semuaPrioritas
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(
                                      p,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _prioritasTerpilih = val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _label('Status'),
                DropdownButtonFormField<String>(
                  initialValue: _statusTerpilih,
                  decoration: _deco(''),
                  items: StatusTugas.semuaStatus
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(s, style: const TextStyle(fontSize: 13)),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _statusTerpilih = val);
                  },
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ],
                const SizedBox(height: 22),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _simpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Simpan',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  InputDecoration _deco(String hint) {
    return InputDecoration(
      hintText: hint.isEmpty ? null : hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
    );
  }
}
