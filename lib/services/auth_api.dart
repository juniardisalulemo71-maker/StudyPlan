import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/app_user.dart';

/// Client untuk endpoint autentikasi PHP/MySQL StudyPlan.
class AuthApi {
  AuthApi._();

  static const Duration _timeout = Duration(seconds: 20);
  static String? _sessionToken;

  static Map<String, String> get sessionHeaders => {
    if (_sessionToken != null) 'X-StudyPlan-Token': _sessionToken!,
  };

  static Future<void> logout() async {
    final headers = sessionHeaders;
    _sessionToken = null;
    if (headers.isEmpty) return;
    try {
      await http.post(AppConfig.endpoint('/logout.php'), headers: headers)
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Sesi lokal tetap ditutup; token server akan kedaluwarsa otomatis.
    }
  }

  static Future<AppUser> login({
    required String username,
    required String password,
  }) async {
    final response = await http
        .post(
          AppConfig.endpoint('/login.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username.trim(), 'password': password}),
        )
        .timeout(_timeout);

    final data = _decode(response);
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Login gagal.');
    }

    final userData = data['user'];
    if (userData is! Map) {
      throw Exception('Respons login dari server tidak valid.');
    }

    final json = Map<String, dynamic>.from(userData);
    final token = data['token'];
    if (token is! String || !RegExp(r'^[a-f0-9]{64}$').hasMatch(token)) {
      throw Exception('Token login tidak valid. Perbarui backend StudyPlan.');
    }
    _sessionToken = token;
    return AppUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      // Password dan hash tidak disimpan di client.
      password: '',
      role: UserRole.values.firstWhere(
        (role) => role.name == json['role'],
        orElse: () => throw Exception('Role pengguna dari server tidak valid.'),
      ),
      nim: json['identity_number']?.toString(),
      prodi: json['prodi']?.toString(),
    );
  }

  static Future<void> register({
    required String name,
    required String username,
    required String password,
    required UserRole role,
    required String email,
    String? identityNumber,
    String? prodi,
  }) async {
    final response = await http
        .post(
          AppConfig.endpoint('/register.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': name.trim(),
            'username': username.trim(),
            'password': password,
            'role': role.name,
            'email': email.trim(),
            'identity_number': identityNumber?.trim(),
            'prodi': prodi?.trim(),
          }),
        )
        .timeout(_timeout);

    final data = _decode(response);
    if (response.statusCode != 201 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Registrasi gagal.');
    }
  }

  static Map<String, dynamic> _decode(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const FormatException('Respons bukan objek JSON.');
    } on FormatException {
      throw Exception(
        'Respons server tidak valid (HTTP ${response.statusCode}).',
      );
    }
  }
}
