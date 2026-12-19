import 'package:flutter_test/flutter_test.dart';
import 'package:sp/models/study_task.dart';

void main() {
  test('data pengumpulan tetap ada saat serialisasi dan copyWith', () {
    const task = StudyTask(
      id: '1',
      title: 'Tugas',
      course: 'OOP',
      description: '',
      lecturer: 'Dosen',
      deadline: '2026-12-25 23:59:59',
      priority: TaskPriority.tinggi,
      status: TaskStatus.selesai,
      student: 'Mahasiswa',
      isSubmitted: true,
      canSubmit: false,
      attachmentName: 'tugas.pdf',
      attachmentSize: 2000,
      submittedAt: '2026-12-24 12:00:00',
      grade: '90.00',
      feedback: 'Baik',
    );
    final copy = StudyTask.fromJson(task.toJson()).copyWith();
    expect(copy.isSubmitted, isTrue);
    expect(copy.canSubmit, isFalse);
    expect(copy.attachmentName, 'tugas.pdf');
    expect(copy.attachmentSize, 2000);
    expect(copy.grade, '90.00');
  });

  test('data lokal lama tanpa kolom tambahan masih dapat dibaca', () {
    final task = StudyTask.fromJson({
      'id': '1', 'title': 'Tugas', 'course': 'OOP', 'description': '',
      'lecturer': 'Dosen', 'deadline': '2026-12-25', 'priority': 'sedang',
      'status': 'belum', 'student': 'Mahasiswa',
    });
    expect(task.isSubmitted, isFalse);
    expect(task.canSubmit, isTrue);
    expect(task.attachmentName, isNull);
  });
}
