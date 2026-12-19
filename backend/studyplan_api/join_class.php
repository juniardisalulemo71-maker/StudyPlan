<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('POST');
$data = bodyJson();
$studentId = requiredInt($data, 'student_id');
requireRole($pdo, $studentId, 'mahasiswa');
$code = strtoupper(trim((string)($data['class_code'] ?? '')));
if ($code === '') respond(400, ['success'=>false,'message'=>'Kode kelas wajib diisi.']);
$stmt = $pdo->prepare('SELECT id FROM classes WHERE class_code=? AND is_active=1 LIMIT 1');
$stmt->execute([$code]); $classId = $stmt->fetchColumn();
if (!$classId) respond(404, ['success'=>false,'message'=>'Kode kelas tidak ditemukan atau sudah tidak aktif.']);
try {
  $pdo->beginTransaction();
  $stmt = $pdo->prepare('INSERT INTO class_members (class_id, student_id) VALUES (?, ?)');
  $stmt->execute([(int)$classId, $studentId]);
  $stmt = $pdo->prepare('INSERT INTO notifications (user_id, task_id, title, message) SELECT ?, t.id, CONCAT("Tugas kelas tersedia: ", t.title), CONCAT("Anda bergabung ke kelas dan dapat mengerjakan tugas ini. Deadline: ", DATE_FORMAT(t.deadline, "%d/%m/%Y %H:%i")) FROM tasks t WHERE t.class_id=?');
  $stmt->execute([$studentId, (int)$classId]);
  $pdo->commit();
  respond(201, ['success'=>true,'message'=>'Berhasil bergabung ke kelas.']);
} catch (PDOException $e) {
  if ($pdo->inTransaction()) $pdo->rollBack();
  if ($e->getCode() === '23000') respond(409, ['success'=>false,'message'=>'Anda sudah terdaftar di kelas ini.']);
  respond(500, ['success'=>false,'message'=>'Gagal bergabung ke kelas.']);
}
