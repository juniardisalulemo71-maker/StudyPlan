<?php
require_once __DIR__ . '/class_api_helpers.php';
requireMethod('POST');
requireSession($pdo);
$token = (string)($_SERVER['HTTP_X_STUDYPLAN_TOKEN'] ?? '');
$stmt = $pdo->prepare('DELETE FROM api_sessions WHERE token_hash = ?');
$stmt->execute([hash('sha256', $token)]);
respond(200, ['success' => true]);
