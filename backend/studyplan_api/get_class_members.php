<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('GET');
$lecturerId=filter_var($_GET['lecturer_id']??null,FILTER_VALIDATE_INT); $classId=filter_var($_GET['class_id']??null,FILTER_VALIDATE_INT);
if(!$lecturerId||!$classId) respond(400,['success'=>false,'message'=>'Parameter tidak valid.']);
requireRole($pdo,(int)$lecturerId,'dosen');
$stmt=$pdo->prepare('SELECT u.id,u.name,u.identity_number,u.prodi,cm.joined_at FROM class_members cm JOIN users u ON u.id=cm.student_id JOIN classes c ON c.id=cm.class_id WHERE c.id=? AND c.lecturer_id=? ORDER BY u.name');
$stmt->execute([(int)$classId,(int)$lecturerId]); respond(200,['success'=>true,'data'=>$stmt->fetchAll()]);
