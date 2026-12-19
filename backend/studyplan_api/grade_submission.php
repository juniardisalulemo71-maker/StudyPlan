<?php
require_once __DIR__ . '/submission_helpers.php';
requireMethod('POST');
$data = bodyJson();
$lecturerId = requiredInt($data, 'lecturer_id');
$taskId = requiredInt($data, 'task_id');
$studentId = requiredInt($data, 'student_id');
requireRole($pdo, $lecturerId, 'dosen');
$grade = filter_var($data['grade'] ?? null, FILTER_VALIDATE_FLOAT);
$feedback = trim((string)($data['feedback'] ?? ''));
if ($grade === false || !is_finite($grade) || $grade < 0 || $grade > 100) {
    respond(400,['success'=>false,'message'=>'Nilai harus antara 0 sampai 100.']);
}
if (strlen($feedback)>20000) respond(400,['success'=>false,'message'=>'Catatan terlalu panjang.']);

try {
    $pdo->beginTransaction();
    $stmt = $pdo->prepare('SELECT id FROM tasks WHERE id=? AND lecturer_id=? FOR UPDATE');
    $stmt->execute([$taskId,$lecturerId]);
    if (!$stmt->fetch()) rollbackAndRespond($pdo,403,'Tugas bukan milik Anda.');
    $stmt = $pdo->prepare("SELECT ts.id FROM task_submissions ts
        JOIN tasks t ON t.id=ts.task_id JOIN class_members cm ON cm.class_id=t.class_id AND cm.student_id=ts.student_id
        LEFT JOIN task_submission_files f ON f.submission_id=ts.id
        WHERE ts.task_id=? AND ts.student_id=? AND t.lecturer_id=?
        AND (COALESCE(TRIM(ts.submission_text),'')<>'' OR f.submission_id IS NOT NULL) FOR UPDATE");
    $stmt->execute([$taskId,$studentId,$lecturerId]);
    $id = $stmt->fetchColumn();
    if (!$id) rollbackAndRespond($pdo,404,'Mahasiswa belum mengumpulkan tugas.');
    $stmt = $pdo->prepare('UPDATE task_submissions SET grade=?,feedback=?,graded_at=NOW() WHERE id=?');
    $stmt->execute([$grade,$feedback,$id]);
    $stmt = $pdo->prepare('INSERT INTO notifications (user_id,task_id,title,message) VALUES (?,?,?,?)');
    $stmt->execute([$studentId,$taskId,'Nilai tugas telah diberikan','Dosen memberikan nilai '.$grade.' untuk tugas Anda.']);
    $pdo->commit();
    respond(200,['success'=>true,'message'=>'Nilai berhasil disimpan.']);
} catch(Throwable $e) {
    error_log($e->getMessage());
    rollbackAndRespond($pdo,500,'Gagal menyimpan nilai.');
}
