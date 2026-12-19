<?php
require_once __DIR__ . '/submission_helpers.php';
requireMethod('GET');
$userId = requiredInt($_GET, 'user_id');
$role = (string)($_GET['role'] ?? '');
if (!in_array($role, ['dosen','mahasiswa'], true)) respond(400, ['success'=>false,'message'=>'Role tidak valid.']);
requireRole($pdo, $userId, $role);

try {
    $deadline = effectiveDeadlineSql();
    if ($role === 'dosen') {
        $sql = "SELECT t.id,t.title,t.description,($deadline) AS deadline,t.priority,
            co.course_name,c.class_name,u.name AS lecturer_name,'belum' AS status,0 AS can_submit
            FROM tasks t JOIN classes c ON c.id=t.class_id
            JOIN courses co ON co.id=c.course_id JOIN users u ON u.id=t.lecturer_id
            WHERE t.lecturer_id=? AND c.lecturer_id=t.lecturer_id
            ORDER BY t.deadline,t.id";
    } else {
        $realSubmission = "(COALESCE(TRIM(ts.submission_text),'')<>'' OR f.submission_id IS NOT NULL)";
        $sql = "SELECT t.id,t.title,t.description,($deadline) AS deadline,t.priority,
            co.course_name,c.class_name,u.name AS lecturer_name,
            CASE WHEN $realSubmission THEN 'selesai'
                WHEN ts.status='dikerjakan' THEN 'dikerjakan' ELSE 'belum' END AS status,
            ($deadline >= NOW()) AS can_submit,
            $realSubmission AS is_submitted,ts.submission_text,
            f.original_name AS attachment_name,f.size_bytes AS attachment_size,
            CASE WHEN $realSubmission THEN ts.submitted_at ELSE NULL END AS submitted_at,
            CASE WHEN $realSubmission THEN ts.grade ELSE NULL END AS grade,
            CASE WHEN $realSubmission THEN ts.feedback ELSE NULL END AS feedback
            FROM tasks t JOIN classes c ON c.id=t.class_id
            JOIN courses co ON co.id=c.course_id JOIN users u ON u.id=t.lecturer_id
            JOIN class_members cm ON cm.class_id=c.id
            LEFT JOIN task_submissions ts ON ts.task_id=t.id AND ts.student_id=cm.student_id
            LEFT JOIN task_submission_files f ON f.submission_id=ts.id
            WHERE cm.student_id=? AND c.is_active=1 ORDER BY t.deadline,t.id";
    }
    $stmt = $pdo->prepare($sql);
    $stmt->execute([$userId]);
    respond(200, ['success'=>true, 'data'=>$stmt->fetchAll()]);
} catch (PDOException $e) {
    error_log($e->getMessage());
    respond(500, ['success'=>false,'message'=>'Gagal memuat tugas. Pastikan migration_upload.sql sudah diimpor.']);
}
