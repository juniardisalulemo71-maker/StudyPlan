import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_api.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _identity = TextEditingController();
  final _email = TextEditingController();
  final _prodi = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  UserRole _role = UserRole.mahasiswa;

  bool _busy = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  String? _passwordMismatch;
  String? _serverError;

  String get _identityLabel {
    return _role == UserRole.dosen ? 'NIDN/NUPTK' : 'NIM';
  }

  bool get _passwordStrong {
    return RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$',
    ).hasMatch(_password.text);
  }

  void _checkConfirm(String value) {
    setState(() {
      if (value.isEmpty || value == _password.text) {
        _passwordMismatch = null;
      } else {
        _passwordMismatch = 'Password tidak sesuai.';
      }
    });
  }

  Future<void> _submit() async {
    setState(() {
      _serverError = null;
      _passwordMismatch = null;
    });

    if (!_form.currentState!.validate()) return;

    if (_identity.text.trim().isEmpty) {
      return;
    }

    if (_confirm.text != _password.text) {
      setState(() {
        _passwordMismatch = 'Password tidak sesuai.';
      });
      return;
    }

    setState(() => _busy = true);

    try {
      await AuthApi.register(
        name: _name.text.trim(),
        username: _identity.text.trim(),
        password: _password.text,
        role: _role,
        email: _email.text.trim(),
        identityNumber: _identity.text.trim(),
        prodi: _role == UserRole.mahasiswa ? _prodi.text.trim() : null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi berhasil. Silakan login.'),
          backgroundColor: Color(0xFF246BCE),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _serverError = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _identity.dispose();
    _email.dispose();
    _prodi.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111722),
      appBar: AppBar(
        title: const Text('Registrasi StudyPlan'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1B2432),
        foregroundColor: const Color(0xFFF1F5F9),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.person_add_alt_1,
                        size: 48,
                        color: Color(0xFF246BCE),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Buat Akun StudyPlan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 22),

                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Nama lengkap',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Nama wajib diisi.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      DropdownButtonFormField<UserRole>(
                        initialValue: _role,
                        decoration: const InputDecoration(
                          labelText: 'Daftar sebagai',
                          border: OutlineInputBorder(),
                        ),
                        items: [UserRole.mahasiswa, UserRole.dosen].map((r) {
                          return DropdownMenuItem(
                            value: r,
                            child: Text(r.label),
                          );
                        }).toList(),
                        onChanged: (r) {
                          setState(() {
                            _role = r ?? UserRole.mahasiswa;
                            _identity.clear();
                          });
                        },
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _identity,
                        decoration: InputDecoration(
                          labelText: _identityLabel,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return '$_identityLabel wajib diisi.';
                          }
                          return null;
                        },
                      ),

                      if (_role == UserRole.mahasiswa) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _prodi,
                          decoration: const InputDecoration(
                            labelText: 'Program studi',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Program studi wajib diisi.';
                            }
                            return null;
                          },
                        ),
                      ],

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) {
                          final email = (v ?? '').trim();
                          if (email.isEmpty) return 'Email wajib diisi.';
                          if (email.length > 254 ||
                              !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                            return 'Format email tidak valid.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _password,
                        obscureText: !_showPassword,
                        onChanged: (_) {
                          setState(() {});
                          _checkConfirm(_confirm.text);
                        },
                        decoration: InputDecoration(
                          labelText: 'Password baru',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            tooltip: _showPassword
                                ? 'Sembunyikan password'
                                : 'Tampilkan password',
                            onPressed: () {
                              setState(() {
                                _showPassword = !_showPassword;
                              });
                            },
                          ),
                        ),
                        validator: (v) {
                          if (v == null || !_passwordStrong) {
                            return 'Password belum memenuhi ketentuan.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Password minimal 8 karakter dan harus mengandung '
                        'huruf besar, huruf kecil, angka, serta karakter khusus.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _confirm,
                        obscureText: !_showConfirmPassword,
                        onChanged: _checkConfirm,
                        decoration: InputDecoration(
                          labelText: 'Konfirmasi password',
                          border: const OutlineInputBorder(),
                          errorText: _passwordMismatch,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            tooltip: _showConfirmPassword
                                ? 'Sembunyikan password'
                                : 'Tampilkan password',
                            onPressed: () {
                              setState(() {
                                _showConfirmPassword =
                                    !_showConfirmPassword;
                              });
                            },
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Konfirmasi password wajib diisi.';
                          }
                          if (v != _password.text) {
                            return 'Password tidak sesuai.';
                          }
                          return null;
                        },
                      ),

                      if (_serverError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _serverError!,
                          style: const TextStyle(
                            color: Color(0xFFEF3340),
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      FilledButton.icon(
                        onPressed: _busy ? null : _submit,
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.person_add),
                        label: Text(
                          _busy ? 'Mendaftarkan...' : 'Registrasi',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}