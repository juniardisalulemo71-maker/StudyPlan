import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/app_user.dart';
import '../models/study_task.dart';
import 'auth_api.dart';

class ClassroomApi {
  static const _timeout = Duration(seconds: 20);

  Future<List<Map<String, dynamic>>> fetchClasses(AppUser user) async {
    final uri = AppConfig.endpoint('/list_classes.php').replace(
      queryParameters: {'user_id': user.id, 'role': user.role.name},
    );
    final data = await _get(uri);
    return (data['data'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<List<StudyTask>> fetchTasks(AppUser user) async {
    final uri = AppConfig.endpoint('/get_tasks.php').replace(
      queryParameters: {'user_id': user.id, 'role': user.role.name},
    );
    final data = await _get(uri);
    return (data['data'] as List? ?? []).map((e) {
      final j = Map<String, dynamic>.from(e as Map);
      return StudyTask(
        id: j['id'].toString(),
        title: (j['title'] ?? '').toString(),
        course: '${j['course_name'] ?? ''} · ${j['class_name'] ?? ''}',
        description: (j['description'] ?? '').toString(),
        lecturer: (j['lecturer_name'] ?? '').toString(),
        deadline: (j['deadline'] ?? '').toString(),
        priority: TaskPriority.values.firstWhere(
          (v) => v.name == j['priority'],
          orElse: () => TaskPriority.sedang,
        ),
        status: TaskStatus.values.firstWhere(
          (v) => v.name == j['status'],
          orElse: () => TaskStatus.belum,
        ),
        student: user.name,
        isSubmitted: j['is_submitted'].toString() == '1' || j['is_submitted'] == true,
        canSubmit: j['can_submit'].toString() == '1' || j['can_submit'] == true,
        submissionText: j['submission_text']?.toString() ?? '',
        attachmentName: j['attachment_name']?.toString(),
        attachmentSize: int.tryParse(j['attachment_size']?.toString() ?? ''),
        submittedAt: j['submitted_at']?.toString(),
        grade: j['grade']?.toString(),
        feedback: j['feedback']?.toString(),
      );
    }).toList();
  }

  Future<List<Map<String, dynamic>>> fetchNotifications(String userId) async {
    final uri = AppConfig.endpoint('/get_notifications.php')
        .replace(queryParameters: {'user_id': userId});
    final data = await _get(uri);
    return (data['data'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> createClass({
    required String lecturerId,
    required String courseName,
    required String className,
  }) async {
    await _post('/create_class.php', {
      'lecturer_id': lecturerId,
      'course_name': courseName,
      'class_name': className,
    });
  }

  Future<void> joinClass({
    required String studentId,
    required String classCode,
  }) async {
    await _post('/join_class.php', {
      'student_id': studentId,
      'class_code': classCode,
    });
  }

  Future<void> createTask({
    required String lecturerId,
    required String classId,
    required String title,
    required String description,
    required DateTime deadline,
    required TaskPriority priority,
  }) async {
    await _post('/create_task.php', {
      'lecturer_id': lecturerId,
      'class_id': classId,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'priority': priority.name,
    });
  }

  Future<void> updateTaskStatus({
    required String studentId,
    required String taskId,
    required TaskStatus status,
  }) async {
    await _post('/update_task_status.php', {
      'student_id': studentId,
      'task_id': taskId,
      'status': status.name,
    });
  }

  Future<void> submitTask({
    required String studentId,
    required String taskId,
    required String submissionText,
    Uint8List? fileBytes,
    String? fileName,
    bool removeFile = false,
  }) async {
    if (fileBytes == null) {
      await _post('/submit_task.php', {
        'student_id': studentId,
        'task_id': taskId,
        'submission_text': submissionText,
        'remove_file': removeFile,
      });
      return;
    }
    if (fileName == null || fileName.isEmpty) {
      throw Exception('Nama file tidak valid.');
    }

    final request = http.MultipartRequest(
      'POST', AppConfig.endpoint('/submit_task.php'),
    );
    request.headers.addAll(AuthApi.sessionHeaders);
    request.fields.addAll({
      'student_id': studentId,
      'task_id': taskId,
      'submission_text': submissionText,
      'remove_file': removeFile ? '1' : '0',
    });
    request.files.add(http.MultipartFile.fromBytes(
      'submission_file', fileBytes, filename: fileName,
    ));
    final streamed = await request.send().timeout(const Duration(seconds: 90));
    final response = await http.Response.fromStream(streamed)
        .timeout(const Duration(seconds: 90));
    _decode(response);
  }

  Future<Uint8List> downloadSubmission({
    required String taskId,
    required String studentId,
  }) async {
    final uri = AppConfig.endpoint('/download_submission.php').replace(
      queryParameters: {'task_id': taskId, 'student_id': studentId},
    );
    final response = await http.get(uri, headers: AuthApi.sessionHeaders)
        .timeout(const Duration(seconds: 90));
    if (response.statusCode != 200 ||
        !(response.headers['content-type'] ?? '').contains('application/octet-stream')) {
      _decode(response);
      throw Exception('Respons unduhan tidak valid.');
    }
    if (response.bodyBytes.isEmpty) throw Exception('File kosong.');
    return response.bodyBytes;
  }

  Future<List<Map<String, dynamic>>> fetchSubmissions({
    required String lecturerId,
    required String taskId,
  }) async {
    final uri = AppConfig.endpoint('/get_task_submissions.php').replace(
      queryParameters: {'lecturer_id': lecturerId, 'task_id': taskId},
    );
    final data = await _get(uri);
    return (data['data'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> gradeSubmission({
    required String lecturerId,
    required String taskId,
    required String studentId,
    required double grade,
    required String feedback,
  }) async {
    await _post('/grade_submission.php', {
      'lecturer_id': lecturerId,
      'task_id': taskId,
      'student_id': studentId,
      'grade': grade,
      'feedback': feedback,
    });
  }

  Future<List<Map<String, dynamic>>> fetchClassMembers({
    required String lecturerId,
    required String classId,
  }) async {
    final uri = AppConfig.endpoint('/get_class_members.php').replace(
      queryParameters: {'lecturer_id': lecturerId, 'class_id': classId},
    );
    final data = await _get(uri);
    return (data['data'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await http.get(uri, headers: AuthApi.sessionHeaders).timeout(_timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(
          AppConfig.endpoint(path),
          headers: {'Content-Type': 'application/json', ...AuthApi.sessionHeaders},
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw Exception(
        'Respons server bukan JSON (HTTP ${response.statusCode}). '
        'Periksa alamat API dan error PHP.',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Respons server tidak valid (HTTP ${response.statusCode}).');
    }
    if (response.statusCode < 200 || response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(decoded['message']?.toString() ?? 'Permintaan gagal.');
    }
    return decoded;
  }
}
