<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('GET');
$lecturerId = requiredInt($_GET, 'lecturer_id');
$taskId = requiredInt($_GET, 'task_id');
requireRole($pdo, $lecturerId, 'dosen');

try {
    $stmt = $pdo->prepare('SELECT id FROM tasks WHERE id=? AND lecturer_id=?');
    $stmt->execute([$taskId, $lecturerId]);
    if (!$stmt->fetch()) respond(403, ['success'=>false,'message'=>'Tugas bukan milik Anda.']);
    $real = "(COALESCE(TRIM(ts.submission_text),'')<>'' OR f.submission_id IS NOT NULL)";
    $stmt = $pdo->prepare("SELECT u.id AS student_id,u.name,u.identity_number,
        CASE WHEN $real THEN 'selesai' WHEN ts.status='dikerjakan' THEN 'dikerjakan' ELSE 'belum' END AS status,
        $real AS is_submitted,ts.submission_text,f.original_name AS attachment_name,
        f.size_bytes AS attachment_size,
        CASE WHEN $real THEN ts.grade ELSE NULL END AS grade,
        CASE WHEN $real THEN ts.feedback ELSE NULL END AS feedback,
        CASE WHEN $real THEN ts.submitted_at ELSE NULL END AS submitted_at
        FROM tasks t JOIN classes c ON c.id=t.class_id
        JOIN class_members cm ON cm.class_id=c.id JOIN users u ON u.id=cm.student_id
        LEFT JOIN task_submissions ts ON ts.task_id=t.id AND ts.student_id=u.id
        LEFT JOIN task_submission_files f ON f.submission_id=ts.id
        WHERE t.id=? AND t.lecturer_id=? ORDER BY u.name");
    $stmt->execute([$taskId, $lecturerId]);
    respond(200, ['success'=>true, 'data'=>$stmt->fetchAll()]);
} catch (PDOException $e) {
    error_log($e->getMessage());
    respond(500, ['success'=>false,'message'=>'Gagal memuat pengumpulan.']);
}
