<?php
require_once __DIR__ . '/config.php';

function requireMethod(string $method): void {
  if ($_SERVER['REQUEST_METHOD'] !== $method) respond(405, ['success' => false, 'message' => 'Metode tidak diizinkan.']);
}
function requiredInt(array $data, string $key): int {
  $value = filter_var($data[$key] ?? null, FILTER_VALIDATE_INT);
  if (!$value || $value < 1) respond(400, ['success' => false, 'message' => "Data $key tidak valid."]);
  return (int)$value;
}
function requireSession(PDO $pdo): array {
  $token = (string)($_SERVER['HTTP_X_STUDYPLAN_TOKEN'] ?? '');
  if (!preg_match('/^[a-f0-9]{64}$/D', $token)) {
    respond(401, ['success'=>false, 'message'=>'Silakan login kembali.']);
  }
  $stmt = $pdo->prepare('SELECT u.id, u.name, u.role FROM api_sessions s
    JOIN users u ON u.id = s.user_id
    WHERE s.token_hash = ? AND s.expires_at > NOW() LIMIT 1');
  $stmt->execute([hash('sha256', $token)]);
  $user = $stmt->fetch();
  if (!$user) respond(401, ['success'=>false, 'message'=>'Sesi berakhir. Silakan login kembali.']);
  return $user;
}

function requireRole(PDO $pdo, int $userId, string $role): array {
  $user = requireSession($pdo);
  if ((int)$user['id'] !== $userId || $user['role'] !== $role) {
    respond(403, ['success'=>false, 'message'=>'Akses tidak diizinkan.']);
  }
  return $user;
}

function makeClassCode(PDO $pdo): string {
  do {
    $code = 'SP' . strtoupper(bin2hex(random_bytes(3)));
    $stmt = $pdo->prepare('SELECT id FROM classes WHERE class_code = ?');
    $stmt->execute([$code]);
  } while ($stmt->fetch());
  return $code;
}
