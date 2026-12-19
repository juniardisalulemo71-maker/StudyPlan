<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('GET');
$userId=filter_var($_GET['user_id']??null,FILTER_VALIDATE_INT);
if(!$userId) respond(400,['success'=>false,'message'=>'ID pengguna tidak valid.']);
$user = requireSession($pdo);
if ((int)$user['id'] !== (int)$userId) respond(403,['success'=>false,'message'=>'Akses tidak diizinkan.']);
$stmt=$pdo->prepare('SELECT id, task_id, title, message, is_read, created_at FROM notifications WHERE user_id=? ORDER BY created_at DESC');
$stmt->execute([(int)$userId]);
respond(200,['success'=>true,'data'=>$stmt->fetchAll()]);

