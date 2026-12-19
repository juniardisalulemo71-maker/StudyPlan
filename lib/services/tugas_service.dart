import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/mata_kuliah.dart';
import '../models/tugas.dart';

class TugasService {
  Future<List<MataKuliah>> fetchMataKuliah() async {
    try {
      final res = await http.get(AppConfig.endpoint('/get_mata_kuliah.php'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['success'] == true && body['data'] is List) {
          return (body['data'] as List)
              .map(
                (e) => MataKuliah.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList();
        }
      } else {
        debugPrint('fetchMataKuliah HTTP ${res.statusCode}: ${res.body}');
      }
    } catch (e) {
      debugPrint('fetchMataKuliah error: $e');
    }
    return const [];
  }

  Future<List<Tugas>> fetchTugas(String idMahasiswa) async {
    try {
      final uri = AppConfig.endpoint('/get_tugas.php')
          .replace(queryParameters: {'id_mahasiswa': idMahasiswa});
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['success'] == true && body['data'] is List) {
          return (body['data'] as List)
              .map((e) => Tugas.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      } else {
        debugPrint('fetchTugas HTTP ${res.statusCode}: ${res.body}');
      }
    } catch (e) {
      debugPrint('fetchTugas error: $e');
    }
    return const [];
  }

  Future<bool> tambahTugas(Tugas tugas) async {
    try {
      final res = await http.post(
        AppConfig.endpoint('/tambah_tugas.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(tugas.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['success'] != true) {
          debugPrint('tambahTugas gagal: ${res.body}');
        }
        return body['success'] == true;
      }
      debugPrint('tambahTugas HTTP ${res.statusCode}: ${res.body}');
      return false;
    } catch (e) {
      debugPrint('tambahTugas error: $e');
      return false;
    }
  }

  Future<bool> updateTugas(Tugas tugas) async {
    try {
      final res = await http.post(
        AppConfig.endpoint('/update_tugas.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(tugas.toJson()),
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['success'] != true) {
          debugPrint('updateTugas gagal: ${res.body}');
        }
        return body['success'] == true;
      }
      debugPrint('updateTugas HTTP ${res.statusCode}: ${res.body}');
      return false;
    } catch (e) {
      debugPrint('updateTugas error: $e');
      return false;
    }
  }

  Future<bool> hapusTugas(String idTugas) async {
    try {
      final res = await http.post(
        AppConfig.endpoint('/hapus_tugas.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idTugas': idTugas}),
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['success'] != true) {
          debugPrint('hapusTugas gagal: ${res.body}');
        }
        return body['success'] == true;
      }
      debugPrint('hapusTugas HTTP ${res.statusCode}: ${res.body}');
      return false;
    } catch (e) {
      debugPrint('hapusTugas error: $e');
      return false;
    }
  }
}
