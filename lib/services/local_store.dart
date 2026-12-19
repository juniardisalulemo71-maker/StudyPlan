import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/study_task.dart';

class LocalStore {
  static const _usersKey = 'studyplan_users_v1';
  static const _tasksKey = 'studyplan_tasks_v1';

  Future<List<AppUser>> users() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_usersKey);
    if (raw == null) {
      final defaults = [
        const AppUser(
          id: 'admin-1',
          name: 'Administrator',
          username: 'admin',
          password: 'admin123',
          role: UserRole.admin,
        ),
        const AppUser(
          id: 'dosen-1',
          name: 'Dosen Demo',
          username: 'dosen',
          password: 'dosen123',
          role: UserRole.dosen,
        ),
        const AppUser(
          id: 'mhs-1',
          name: 'Mahasiswa Demo',
          username: 'mahasiswa',
          password: 'mhs123',
          role: UserRole.mahasiswa,
          nim: 'D0224014',
          prodi: 'Informatika',
        ),
      ];
      await saveUsers(defaults);
      return defaults;
    }
    return (jsonDecode(raw) as List)
        .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveUsers(List<AppUser> list) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _usersKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<StudyTask>> tasks() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_tasksKey);
    if (raw == null) {
      final sample = [
        const StudyTask(
          id: 'task-1',
          title: 'Makalah Sistem Informasi',
          course: 'Sistem Informasi',
          description: 'Buat makalah dan presentasi kelompok.',
          lecturer: 'Dosen Demo',
          deadline: '2026-12-25',
          priority: TaskPriority.tinggi,
          status: TaskStatus.belum,
          student: 'Mahasiswa Demo',
        ),
        const StudyTask(
          id: 'task-2',
          title: 'Latihan Pemrograman',
          course: 'Pemrograman',
          description: 'Selesaikan latihan OOP.',
          lecturer: 'Dosen Demo',
          deadline: '2026-12-22',
          priority: TaskPriority.sedang,
          status: TaskStatus.dikerjakan,
          student: 'Mahasiswa Demo',
        ),
      ];
      await saveTasks(sample);
      return sample;
    }
    return (jsonDecode(raw) as List)
        .map((e) => StudyTask.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveTasks(List<StudyTask> list) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _tasksKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}
