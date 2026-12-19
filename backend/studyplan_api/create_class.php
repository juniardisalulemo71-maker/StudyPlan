<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('POST');
$data = bodyJson();
$lecturerId = requiredInt($data, 'lecturer_id');
$lecturer = requireRole($pdo, $lecturerId, 'dosen');
$courseName = trim((string)($data['course_name'] ?? ''));
$className = trim((string)($data['class_name'] ?? ''));
if ($courseName === '' || $className === '') respond(400, ['success'=>false,'message'=>'Nama mata kuliah dan kelas wajib diisi.']);
try {
  $pdo->beginTransaction();
  $stmt = $pdo->prepare('SELECT id FROM courses WHERE lecturer_id = ? AND course_name = ? LIMIT 1');
  $stmt->execute([$lecturerId, $courseName]);
  $courseId = $stmt->fetchColumn();
  if (!$courseId) {
    $stmt = $pdo->prepare('INSERT INTO courses (lecturer_id, course_name) VALUES (?, ?)');
    $stmt->execute([$lecturerId, $courseName]);
    $courseId = (int)$pdo->lastInsertId();
  }
  $code = makeClassCode($pdo);
  $stmt = $pdo->prepare('INSERT INTO classes (course_id, lecturer_id, class_name, class_code) VALUES (?, ?, ?, ?)');
  $stmt->execute([$courseId, $lecturerId, $className, $code]);
  $classId = (int)$pdo->lastInsertId();
  $pdo->commit();
  respond(201, ['success'=>true,'message'=>'Kelas berhasil dibuat.','data'=>['id'=>(string)$classId,'course_id'=>(string)$courseId,'course_name'=>$courseName,'class_name'=>$className,'class_code'=>$code,'lecturer_name'=>$lecturer['name'],'member_count'=>0]]);
} catch (Throwable $e) {
  if ($pdo->inTransaction()) $pdo->rollBack();
  respond(500, ['success'=>false,'message'=>'Gagal membuat kelas.']);
}
