import 'package:flutter/material.dart';

import '../services/admin_api.dart';

class AdminPanel extends StatelessWidget {
  final int tab;
  final AdminSnapshot? snapshot;
  final String? error;
  final Future<void> Function() onRefresh;

  const AdminPanel({
    super.key,
    required this.tab,
    required this.snapshot,
    required this.error,
    required this.onRefresh,
  });

  String _value(Map<String, dynamic> row, String key) {
    final value = row[key]?.toString().trim() ?? '';
    return value.isEmpty ? '-' : value;
  }

  int _count(Map<String, dynamic> row, String key) =>
      int.tryParse(row[key]?.toString() ?? '') ?? 0;

  String _role(Map<String, dynamic> user) {
    switch (user['role']) {
      case 'admin':
        return 'Admin';
      case 'dosen':
        return 'Dosen';
      case 'mahasiswa':
        return 'Mahasiswa';
      default:
        return _value(user, 'role');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = snapshot;
    if (error != null || data == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(error ?? 'Data admin belum tersedia.',
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => onRefresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    switch (tab) {
      case 1:
        return _usersView(context, data);
      case 2:
        return _tasksView(context, data);
      default:
        return _summary(context, data);
    }
  }

  Widget _heading(BuildContext context, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
          const SizedBox(height: 6),
          Text(subtitle),
        ],
      ),
    );
  }

  Widget _summary(BuildContext context, AdminSnapshot data) {
    int usersWithRole(String role) =>
        data.users.where((user) => user['role'] == role).length;
    final submissions = data.tasks.fold<int>(
        0, (sum, task) => sum + _count(task, 'submitted_count'));
    final graded = data.tasks.fold<int>(
        0, (sum, task) => sum + _count(task, 'graded_count'));

    Widget stat(String label, int number, IconData icon) {
      return SizedBox(
        width: 200,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$number',
                          style: Theme.of(context).textTheme.headlineSmall),
                      Text(label),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      children: [
        _heading(context, 'Panel Admin', 'Ringkasan data StudyPlan dari database.'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            stat('Total pengguna', data.users.length, Icons.people_outline),
            stat('Admin', usersWithRole('admin'), Icons.admin_panel_settings),
            stat('Dosen', usersWithRole('dosen'), Icons.co_present),
            stat('Mahasiswa', usersWithRole('mahasiswa'), Icons.school),
            stat('Total tugas', data.tasks.length, Icons.assignment_outlined),
            stat('Total pengumpulan', submissions, Icons.upload_file),
            stat('Kiriman dinilai', graded, Icons.task_alt),
          ],
        ),
      ],
    );
  }

  Widget _usersView(BuildContext context, AdminSnapshot data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(context, 'Daftar pengguna',
            '${data.users.length} akun terdaftar.'),
        Expanded(
          child: data.users.isEmpty
              ? const Center(child: Text('Belum ada pengguna.'))
              : ListView.builder(
                  itemCount: data.users.length,
                  itemBuilder: (context, index) {
                    final user = data.users[index];
                    final icon = user['role'] == 'admin'
                        ? Icons.admin_panel_settings
                        : user['role'] == 'dosen'
                            ? Icons.co_present
                            : Icons.school;
                    final identity = _value(user, 'identity_number');
                    final role = _role(user);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(child: Icon(icon)),
                        title: Text(_value(user, 'name')),
                        subtitle: Text(
                          '${_value(user, 'username')} • $role\n'
                          'Email: ${_value(user, 'email')}${identity == '-' ? '' : '\nNIM/NIDN: $identity'}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _details(
                          context,
                          _value(user, 'name'),
                          {
                            'Username': _value(user, 'username'),
                            'Role': role,
                            'NIM/NIDN': identity,
                            'Program studi': _value(user, 'prodi'),
                            'Email': _value(user, 'email'),
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _tasksView(BuildContext context, AdminSnapshot data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(context, 'Daftar tugas',
            '${data.tasks.length} tugas dari seluruh kelas.'),
        Expanded(
          child: data.tasks.isEmpty
              ? const Center(child: Text('Belum ada tugas.'))
              : ListView.builder(
                  itemCount: data.tasks.length,
                  itemBuilder: (context, index) {
                    final task = data.tasks[index];
                    final members = _count(task, 'member_count');
                    final submitted = _count(task, 'submitted_count');
                    final graded = _count(task, 'graded_count');
                    final course = _value(task, 'course_name');
                    final className = _value(task, 'class_name');
                    final deadline = _value(task, 'deadline');
                    final lecturer = _value(task, 'lecturer_name');
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                            child: Icon(Icons.assignment_outlined)),
                        title: Text(_value(task, 'title')),
                        subtitle: Text(
                          '$course • $className\n'
                          'Dosen: $lecturer\n'
                          'Deadline: $deadline\n'
                          'Pengumpulan: $submitted/$members • Dinilai: $graded',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _details(
                          context,
                          _value(task, 'title'),
                          {
                            'Mata kuliah': course,
                            'Kelas': className,
                            'Kode kelas': _value(task, 'class_code'),
                            'Status kelas': _count(task, 'is_active') == 1
                                ? 'Aktif' : 'Tidak aktif',
                            'Dosen': lecturer,
                            'Deadline': deadline,
                            'Prioritas': _value(task, 'priority'),
                            'Pengumpulan': '$submitted dari $members mahasiswa',
                            'Dinilai': '$graded kiriman',
                            'Deskripsi': _value(task, 'description'),
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _details(BuildContext context, String title, Map<String, String> rows) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows.entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.key,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(entry.value),
                  ],
                ),
              )).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
