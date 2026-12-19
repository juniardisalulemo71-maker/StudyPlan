<?php
require_once __DIR__ . '/submission_helpers.php';
requireMethod('POST');

$contentType = strtolower((string)($_SERVER['CONTENT_TYPE'] ?? ''));
$isMultipart = strpos($contentType, 'multipart/form-data') === 0;
$data = $isMultipart ? $_POST : bodyJson();
if ($isMultipart && !$data && !$_FILES) {
    respond(413, ['success'=>false, 'message'=>'Ukuran permintaan melebihi batas post_max_size PHP.']);
}
$studentId = requiredInt($data, 'student_id');
$taskId = requiredInt($data, 'task_id');
requireRole($pdo, $studentId, 'mahasiswa');
$content = trim((string)($data['submission_text'] ?? ''));
if (strlen($content) > 20000) respond(400, ['success'=>false, 'message'=>'Jawaban terlalu panjang. Maksimal 20.000 byte.']);
$remove = filter_var($data['remove_file'] ?? false, FILTER_VALIDATE_BOOLEAN);
$file = $isMultipart ? readSubmissionFile() : null;

try {
    $pdo->beginTransaction();
    $deadline = effectiveDeadlineSql();
    $stmt = $pdo->prepare("SELECT t.id, t.title, t.lecturer_id, ($deadline >= NOW()) AS can_submit
        FROM tasks t JOIN classes c ON c.id=t.class_id
        JOIN class_members cm ON cm.class_id=c.id
        WHERE t.id=? AND cm.student_id=? AND c.is_active=1 FOR UPDATE");
    $stmt->execute([$taskId, $studentId]);
    $task = $stmt->fetch();
    if (!$task) rollbackAndRespond($pdo, 403, 'Tugas bukan bagian dari kelas aktif Anda.');
    if (!(int)$task['can_submit']) rollbackAndRespond($pdo, 409, 'Deadline sudah lewat. Pengumpulan ditutup.');

    $stmt = $pdo->prepare('SELECT ts.id, f.submission_id AS has_file FROM task_submissions ts
        LEFT JOIN task_submission_files f ON f.submission_id=ts.id
        WHERE ts.task_id=? AND ts.student_id=? FOR UPDATE');
    $stmt->execute([$taskId, $studentId]);
    $existing = $stmt->fetch();
    $keepFile = $existing && $existing['has_file'] !== null && !$remove && !$file;
    if ($content === '' && !$file && !$keepFile) {
        rollbackAndRespond($pdo, 400, 'Masukkan jawaban/tautan atau pilih file.');
    }

    $stmt = $pdo->prepare("INSERT INTO task_submissions
        (task_id, student_id, status, submission_text, submitted_at)
        VALUES (?, ?, 'selesai', ?, NOW())
        ON DUPLICATE KEY UPDATE status='selesai', submission_text=VALUES(submission_text),
        submitted_at=NOW(), grade=NULL, feedback=NULL, graded_at=NULL");
    $stmt->execute([$taskId, $studentId, $content]);
    $stmt = $pdo->prepare('SELECT id FROM task_submissions WHERE task_id=? AND student_id=?');
    $stmt->execute([$taskId, $studentId]);
    $submissionId = (int)$stmt->fetchColumn();

    if ($file) {
        $stmt = $pdo->prepare('INSERT INTO task_submission_files
            (submission_id, original_name, size_bytes, file_content) VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE original_name=VALUES(original_name),
            size_bytes=VALUES(size_bytes), file_content=VALUES(file_content)');
        $stmt->bindValue(1, $submissionId, PDO::PARAM_INT);
        $stmt->bindValue(2, $file['name']);
        $stmt->bindValue(3, $file['size'], PDO::PARAM_INT);
        $stmt->bindValue(4, $file['bytes'], PDO::PARAM_LOB);
        $stmt->execute();
    } elseif ($remove) {
        $stmt = $pdo->prepare('DELETE FROM task_submission_files WHERE submission_id=?');
        $stmt->execute([$submissionId]);
    }

    $stmt = $pdo->prepare('INSERT INTO notifications (user_id, task_id, title, message) VALUES (?, ?, ?, ?)');
    $stmt->execute([(int)$task['lecturer_id'], $taskId, 'Pengumpulan tugas', 'Mahasiswa mengumpulkan tugas: '.$task['title']]);
    $pdo->commit();
    respond(200, ['success'=>true, 'message'=>'Tugas berhasil dikumpulkan.']);
} catch (Throwable $e) {
    error_log($e->getMessage());
    rollbackAndRespond($pdo, 500, 'Gagal menyimpan pengumpulan. Periksa migrasi database dan batas upload.');
}
