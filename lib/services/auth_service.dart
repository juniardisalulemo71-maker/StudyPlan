import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/mahasiswa.dart';

class AuthResult {
  final bool success;
  final String message;
  final String? errorField;
  final Mahasiswa? mahasiswa;

  const AuthResult({
    required this.success,
    required this.message,
    this.errorField,
    this.mahasiswa,
  });
}

class AuthService {
  static const String _sessionKey = 'logged_in_mahasiswa';

  Future<AuthResult> register({
    required String nama,
    required String email,
    String noHp = '',
    required String password,
    String prodi = 'Informatika',
    String idMahasiswa = '',
  }) async {
    try {
      final response = await http.post(
        AppConfig.endpoint('/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'idMahasiswa': idMahasiswa,
          'nama': nama.trim(),
          'email': email.trim().toLowerCase(),
          'no_hp': noHp.trim(),
          'password': password,
          'prodi': prodi.trim(),
        }),
      );

      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      final bool isSuccess = body['success'] == true;
      final String message =
          body['message']?.toString() ??
          (isSuccess ? 'Registrasi berhasil.' : 'Registrasi gagal.');
      final String? errorField = body['field']?.toString();

      if (isSuccess && body['data'] is Map<String, dynamic>) {
        final mhs = Mahasiswa.fromJson(body['data'] as Map<String, dynamic>);
        await saveSession(mhs);
        return AuthResult(
          success: true,
          message: message,
          errorField: errorField,
          mahasiswa: mhs,
        );
      }

      return AuthResult(
        success: false,
        message: message,
        errorField: errorField,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Tidak dapat terhubung ke server: $e',
      );
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        AppConfig.endpoint('/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'password': password,
        }),
      );

      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      final bool isSuccess = body['success'] == true;
      final String message =
          body['message']?.toString() ??
          (isSuccess ? 'Login berhasil.' : 'Email atau password salah.');
      final String? errorField = body['field']?.toString();

      if (isSuccess && body['data'] is Map<String, dynamic>) {
        final mhs = Mahasiswa.fromJson(body['data'] as Map<String, dynamic>);
        await saveSession(mhs);
        return AuthResult(
          success: true,
          message: message,
          errorField: errorField,
          mahasiswa: mhs,
        );
      }

      return AuthResult(
        success: false,
        message: message,
        errorField: errorField,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Tidak dapat terhubung ke server: $e',
      );
    }
  }

  Future<void> saveSession(Mahasiswa mahasiswa) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(mahasiswa.toJson()));
  }

  Future<Mahasiswa?> getSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return Mahasiswa.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
