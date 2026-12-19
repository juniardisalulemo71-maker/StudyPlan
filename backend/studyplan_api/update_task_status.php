<?php
require_once __DIR__ . '/submission_helpers.php';
requireMethod('POST');
$data = bodyJson();
$studentId = requiredInt($data, 'student_id');
$taskId = requiredInt($data, 'task_id');
requireRole($pdo, $studentId, 'mahasiswa');

$status = (string)($data['status'] ?? '');
if (!in_array($status,['belum','dikerjakan'],true)) {
    respond(400,['success'=>false,'message'=>'Untuk menyelesaikan tugas, kumpulkan file atau jawaban.']);
}
try {
    $pdo->beginTransaction();
    $stmt = $pdo->prepare('SELECT t.id FROM tasks t JOIN class_members cm ON cm.class_id=t.class_id
        JOIN classes c ON c.id=t.class_id WHERE t.id=? AND cm.student_id=? AND c.is_active=1 FOR UPDATE');
    $stmt->execute([$taskId,$studentId]);
    if (!$stmt->fetch()) rollbackAndRespond($pdo,403,'Tugas bukan bagian dari kelas aktif Anda.');
    $stmt = $pdo->prepare("SELECT ts.id FROM task_submissions ts
        LEFT JOIN task_submission_files f ON f.submission_id=ts.id WHERE ts.task_id=? AND ts.student_id=?
        AND (COALESCE(TRIM(ts.submission_text),'')<>'' OR f.submission_id IS NOT NULL)");
    $stmt->execute([$taskId,$studentId]);
    if ($stmt->fetch()) rollbackAndRespond($pdo,409,'Tugas telah dikumpulkan.');
    $stmt = $pdo->prepare('INSERT INTO task_submissions (task_id,student_id,status) VALUES (?,?,?)
        ON DUPLICATE KEY UPDATE status=VALUES(status), submitted_at=NULL');
    $stmt->execute([$taskId,$studentId,$status]);
    $pdo->commit();
    respond(200,['success'=>true,'message'=>'Status tugas diperbarui.']);
} catch(Throwable $e) {
    error_log($e->getMessage());
    rollbackAndRespond($pdo,500,'Gagal memperbarui status.');
}
