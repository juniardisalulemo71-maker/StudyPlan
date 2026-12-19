import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'auth_api.dart';

class AdminSnapshot {
  final List<Map<String, dynamic>> users;
  final List<Map<String, dynamic>> tasks;

  const AdminSnapshot({required this.users, required this.tasks});
}

class AdminApi {
  Future<AdminSnapshot> fetchOverview() async {
    final response = await http.get(
      AppConfig.endpoint('/admin_overview.php'),
      headers: AuthApi.sessionHeaders,
    ).timeout(const Duration(seconds: 20));

    final dynamic data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception(
        'Respons admin tidak valid (HTTP ${response.statusCode}). '
        'Periksa file admin_overview.php di XAMPP.',
      );
    }
    if (data is! Map<String, dynamic>) {
      throw Exception('Format respons admin tidak valid.');
    }
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Gagal memuat data admin.');
    }

    List<Map<String, dynamic>> readRows(String key) {
      final rows = data[key];
      if (rows is! List || rows.any((row) => row is! Map)) {
        throw Exception('Format daftar $key tidak valid.');
      }
      return rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
    }

    return AdminSnapshot(users: readRows('users'), tasks: readRows('tasks'));
  }
}
