<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('POST');
$data = bodyJson();
$lecturerId = requiredInt($data, 'lecturer_id');
$classId = requiredInt($data, 'class_id');
requireRole($pdo, $lecturerId, 'dosen');
$title = trim((string)($data['title'] ?? ''));
$description = trim((string)($data['description'] ?? ''));
$deadline = trim((string)($data['deadline'] ?? ''));
$priority = (string)($data['priority'] ?? 'sedang');
if ($title === '' || $deadline === '' || !in_array($priority, ['rendah','sedang','tinggi'], true)) respond(400, ['success'=>false,'message'=>'Judul, deadline, atau prioritas tidak valid.']);
try { $date = new DateTime($deadline); } catch (Throwable $e) { respond(400, ['success'=>false,'message'=>'Format deadline tidak valid.']); }
$stmt = $pdo->prepare('SELECT id FROM classes WHERE id=? AND lecturer_id=? AND is_active=1');
$stmt->execute([$classId, $lecturerId]);
if (!$stmt->fetch()) respond(403, ['success'=>false,'message'=>'Kelas tidak ditemukan atau bukan milik Anda.']);
try {
  $pdo->beginTransaction();
  $stmt = $pdo->prepare('INSERT INTO tasks (class_id, lecturer_id, title, description, deadline, priority) VALUES (?, ?, ?, ?, ?, ?)');
  $stmt->execute([$classId, $lecturerId, $title, $description, $date->format('Y-m-d H:i:s'), $priority]);
  $taskId = (int)$pdo->lastInsertId();
  $stmt = $pdo->prepare('INSERT INTO notifications (user_id, task_id, title, message) SELECT cm.student_id, ?, ?, ? FROM class_members cm WHERE cm.class_id=?');
  $stmt->execute([$taskId, 'Tugas baru: '.$title, 'Dosen mengunggah tugas baru. Deadline: '.$date->format('d/m/Y H:i'), $classId]);
  $pdo->commit();
  respond(201, ['success'=>true,'message'=>'Tugas berhasil dibagikan kepada anggota kelas.','task_id'=>(string)$taskId]);
} catch (Throwable $e) {
  if ($pdo->inTransaction()) $pdo->rollBack();
  respond(500, ['success'=>false,'message'=>'Gagal menyimpan tugas.']);
}
