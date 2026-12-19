enum TaskStatus { belum, dikerjakan, selesai }

enum TaskPriority { rendah, sedang, tinggi }

extension TaskStatusLabel on TaskStatus {
  String get label => switch (this) {
    TaskStatus.belum => 'Belum dikerjakan',
    TaskStatus.dikerjakan => 'Sedang dikerjakan',
    TaskStatus.selesai => 'Selesai',
  };
}

extension TaskPriorityLabel on TaskPriority {
  String get label => switch (this) {
    TaskPriority.rendah => 'Rendah',
    TaskPriority.sedang => 'Sedang',
    TaskPriority.tinggi => 'Tinggi',
  };
}

class StudyTask {
  final String id;
  final String title;
  final String course;
  final String description;
  final String lecturer;
  final String deadline;
  final TaskPriority priority;
  final TaskStatus status;
  final String student;
  final bool isSubmitted;
  final bool canSubmit;
  final String submissionText;
  final String? attachmentName;
  final int? attachmentSize;
  final String? submittedAt;
  final String? grade;
  final String? feedback;

  const StudyTask({
    required this.id,
    required this.title,
    required this.course,
    required this.description,
    required this.lecturer,
    required this.deadline,
    required this.priority,
    required this.status,
    required this.student,
    this.isSubmitted = false,
    this.canSubmit = true,
    this.submissionText = '',
    this.attachmentName,
    this.attachmentSize,
    this.submittedAt,
    this.grade,
    this.feedback,
  });

  StudyTask copyWith({TaskStatus? status}) => StudyTask(
    id: id,
    title: title,
    course: course,
    description: description,
    lecturer: lecturer,
    deadline: deadline,
    priority: priority,
    status: status ?? this.status,
    student: student,
    isSubmitted: isSubmitted,
    canSubmit: canSubmit,
    submissionText: submissionText,
    attachmentName: attachmentName,
    attachmentSize: attachmentSize,
    submittedAt: submittedAt,
    grade: grade,
    feedback: feedback,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'course': course,
    'description': description,
    'lecturer': lecturer,
    'deadline': deadline,
    'priority': priority.name,
    'status': status.name,
    'student': student,
    'is_submitted': isSubmitted,
    'can_submit': canSubmit,
    'submission_text': submissionText,
    'attachment_name': attachmentName,
    'attachment_size': attachmentSize,
    'submitted_at': submittedAt,
    'grade': grade,
    'feedback': feedback,
  };

  factory StudyTask.fromJson(Map<String, dynamic> j) => StudyTask(
    id: j['id'],
    title: j['title'],
    course: j['course'],
    description: j['description'],
    lecturer: j['lecturer'],
    deadline: j['deadline'],
    priority: TaskPriority.values.firstWhere((e) => e.name == j['priority']),
    status: TaskStatus.values.firstWhere((e) => e.name == j['status']),
    student: j['student'],
    isSubmitted: j['is_submitted'] == true || j['is_submitted'].toString() == '1',
    canSubmit: j['can_submit'] == null || j['can_submit'] == true || j['can_submit'].toString() == '1',
    submissionText: j['submission_text']?.toString() ?? '',
    attachmentName: j['attachment_name']?.toString(),
    attachmentSize: int.tryParse(j['attachment_size']?.toString() ?? ''),
    submittedAt: j['submitted_at']?.toString(),
    grade: j['grade']?.toString(),
    feedback: j['feedback']?.toString(),
  );
}
