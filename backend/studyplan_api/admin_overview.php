<?php
require_once __DIR__ . '/submission_helpers.php';

requireMethod('GET');
$admin = requireSession($pdo);
if ($admin['role'] !== 'admin') {
    respond(403, ['success'=>false, 'message'=>'Akses khusus administrator.']);
}

header('Cache-Control: no-store');

try {
    // Email tersedia setelah migrasi registrasi email; akun lama tetap tampil.
    $hasEmails = (int)$pdo->query("SELECT COUNT(*) FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_emails'")->fetchColumn() > 0;
    $emailSelect = $hasEmails ? 'e.email' : 'NULL AS email';
    $emailJoin = $hasEmails ? 'LEFT JOIN user_emails e ON e.user_id = u.id' : '';

    // Jangan mengirim password_hash atau token.
    $users = $pdo->query("SELECT u.id, u.name, u.username, u.role,
        u.identity_number, u.prodi, $emailSelect
        FROM users u $emailJoin
        ORDER BY u.name, u.id")->fetchAll();

    // Hitung anggota kelas dan kiriman nyata (teks atau file), bukan sekadar status.
    $deadline = effectiveDeadlineSql();
    $tasks = $pdo->query("SELECT t.id, t.title, t.description,
        ($deadline) AS deadline, t.priority,
        c.class_name, c.class_code, c.is_active, co.course_name,
        u.name AS lecturer_name,
        COALESCE(p.member_count, 0) AS member_count,
        COALESCE(p.submitted_count, 0) AS submitted_count,
        COALESCE(p.graded_count, 0) AS graded_count
        FROM tasks t
        JOIN classes c ON c.id = t.class_id
        JOIN courses co ON co.id = c.course_id
        JOIN users u ON u.id = t.lecturer_id
        LEFT JOIN (
            SELECT tt.id AS task_id,
                COUNT(cm.student_id) AS member_count,
                SUM(CASE WHEN COALESCE(TRIM(ts.submission_text), '') <> ''
                    OR f.submission_id IS NOT NULL THEN 1 ELSE 0 END) AS submitted_count,
                SUM(CASE WHEN (COALESCE(TRIM(ts.submission_text), '') <> ''
                    OR f.submission_id IS NOT NULL) AND ts.grade IS NOT NULL
                    THEN 1 ELSE 0 END) AS graded_count
            FROM tasks tt
            JOIN class_members cm ON cm.class_id = tt.class_id
            LEFT JOIN task_submissions ts
                ON ts.task_id = tt.id AND ts.student_id = cm.student_id
            LEFT JOIN task_submission_files f ON f.submission_id = ts.id
            GROUP BY tt.id
        ) p ON p.task_id = t.id
        ORDER BY t.deadline, t.id")->fetchAll();

    respond(200, ['success'=>true, 'users'=>$users, 'tasks'=>$tasks]);
} catch (PDOException $e) {
    error_log($e->getMessage());
    respond(500, ['success'=>false, 'message'=>'Gagal memuat data admin. Periksa database studyplan dan migrasi upload.']);
}
