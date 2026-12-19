<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('GET');
$userId = filter_var($_GET['user_id'] ?? null, FILTER_VALIDATE_INT);
$role = (string)($_GET['role'] ?? '');
if (!$userId || !in_array($role, ['dosen','mahasiswa'], true)) respond(400, ['success'=>false,'message'=>'Parameter pengguna tidak valid.']);
requireRole($pdo, (int)$userId, $role);
if ($role === 'dosen') {
  $sql = 'SELECT c.id, c.course_id, co.course_name, c.class_name, c.class_code, u.name AS lecturer_name,
          (SELECT COUNT(*) FROM class_members cm WHERE cm.class_id=c.id) AS member_count
          FROM classes c JOIN courses co ON co.id=c.course_id JOIN users u ON u.id=c.lecturer_id
          WHERE c.lecturer_id=? ORDER BY co.course_name, c.class_name';
} else {
  $sql = 'SELECT c.id, c.course_id, co.course_name, c.class_name, c.class_code, u.name AS lecturer_name,
          (SELECT COUNT(*) FROM class_members cm2 WHERE cm2.class_id=c.id) AS member_count
          FROM class_members cm JOIN classes c ON c.id=cm.class_id JOIN courses co ON co.id=c.course_id JOIN users u ON u.id=c.lecturer_id
          WHERE cm.student_id=? AND c.is_active=1 ORDER BY co.course_name, c.class_name';
}
$stmt = $pdo->prepare($sql); $stmt->execute([(int)$userId]);
respond(200, ['success'=>true,'data'=>$stmt->fetchAll()]);
