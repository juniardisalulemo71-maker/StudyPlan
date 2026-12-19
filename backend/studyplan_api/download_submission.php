<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('GET');
$user = requireSession($pdo);
$taskId = requiredInt($_GET, 'task_id');
$studentId = requiredInt($_GET, 'student_id');
if (!in_array($user['role'], ['mahasiswa','dosen'], true)) {
    respond(403, ['success'=>false,'message'=>'Akses tidak diizinkan.']);
}

try {
    $sql = "SELECT f.original_name,f.size_bytes,f.file_content
        FROM task_submission_files f JOIN task_submissions ts ON ts.id=f.submission_id
        JOIN tasks t ON t.id=ts.task_id
        WHERE ts.task_id=? AND ts.student_id=?";
    $params = [$taskId,$studentId];
    if ($user['role'] === 'dosen') {
        $sql .= ' AND t.lecturer_id=?';
        $params[] = (int)$user['id'];
    } else {
        $sql .= ' AND ts.student_id=?';
        $params[] = (int)$user['id'];
    }
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $file = $stmt->fetch();
    if (!$file) respond(404, ['success'=>false,'message'=>'File tidak ditemukan atau akses ditolak.']);

    $bytes = is_resource($file['file_content'])
        ? stream_get_contents($file['file_content'])
        : $file['file_content'];
    if (!is_string($bytes) || strlen($bytes) !== (int)$file['size_bytes']) {
        respond(500, ['success'=>false,'message'=>'Isi lampiran tidak lengkap.']);
    }
    $safeName = preg_replace('/[^A-Za-z0-9._-]/', '_', (string)$file['original_name']);
    header('Content-Type: application/octet-stream');
    header('Content-Disposition: attachment; filename="'.$safeName.'"');
    header('X-Content-Type-Options: nosniff');
    header('Cache-Control: private, no-store');
    header('Content-Length: '.(int)$file['size_bytes']);
    echo $bytes;
    exit;
} catch (Throwable $e) {
    error_log($e->getMessage());
    respond(500, ['success'=>false,'message'=>'Gagal mengunduh file.']);
}
