import 'package:flutter/material.dart';

import '../models/mahasiswa.dart';

class ProfilPage extends StatefulWidget {
  final Mahasiswa mahasiswa;
  final ValueChanged<Mahasiswa> onSimpanProfil;

  const ProfilPage({
    super.key,
    required this.mahasiswa,
    required this.onSimpanProfil,
  });

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  final _passwordBaruController = TextEditingController();
  final _konfirmasiPassController = TextEditingController();
  String? _pesanInfo;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.mahasiswa.nama);
    _emailController = TextEditingController(text: widget.mahasiswa.email);
  }

  void _simpanProfil() {
    final baru = _passwordBaruController.text;
    final konfirm = _konfirmasiPassController.text;

    if (baru.isNotEmpty && baru != konfirm) {
      setState(() => _pesanInfo = 'Password baru dan konfirmasi harus sama.');
      return;
    }

    widget.mahasiswa.nama = _namaController.text.trim().isEmpty
        ? widget.mahasiswa.nama
        : _namaController.text.trim();
    widget.mahasiswa.email = _emailController.text.trim().isEmpty
        ? widget.mahasiswa.email
        : _emailController.text.trim();
    if (baru.isNotEmpty) {
      widget.mahasiswa.password = baru;
    }

    widget.onSimpanProfil(widget.mahasiswa);
    _passwordBaruController.clear();
    _konfirmasiPassController.clear();
    setState(() => _pesanInfo = 'Profil berhasil diperbarui.');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordBaruController.dispose();
    _konfirmasiPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inisial = widget.mahasiswa.nama.isNotEmpty
        ? widget.mahasiswa.nama.substring(0, 1).toUpperCase()
        : 'M';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profil Saya',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: const Color(0xFFE0E7FF),
                      child: Text(
                        inisial,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4F46E5),
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.mahasiswa.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            widget.mahasiswa.email,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'ID / Prodi',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        Text(
                          '${widget.mahasiswa.idMahasiswa} · ${widget.mahasiswa.prodi}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ubah Profil & Password',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Nama Lengkap',
                                style: TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _namaController,
                                decoration: _deco('Nama lengkap'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Email',
                                style: TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _emailController,
                                decoration: _deco('Email'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Password Baru',
                                style: TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _passwordBaruController,
                                obscureText: true,
                                decoration: _deco('Password baru'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Konfirmasi Password',
                                style: TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _konfirmasiPassController,
                                obscureText: true,
                                decoration: _deco('Konfirmasi password'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_pesanInfo != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _pesanInfo!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4F46E5),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: _simpanProfil,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Simpan',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _deco(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
    );
  }
}
