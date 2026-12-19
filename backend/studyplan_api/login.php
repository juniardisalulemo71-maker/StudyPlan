<?php
require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, [
        'success' => false,
        'message' => 'Metode tidak diizinkan.'
    ]);
}

$data = bodyJson();

$username = trim((string)($data['username'] ?? ''));
$password = (string)($data['password'] ?? '');

if ($username === '') {
    respond(400, [
        'success' => false,
        'message' => 'NIM/Username wajib diisi.'
    ]);
}

if ($password === '') {
    respond(400, [
        'success' => false,
        'message' => 'Password wajib diisi.'
    ]);
}

// Cari akun berdasarkan username tanpa meminta role dari Flutter.
$stmt = $pdo->prepare(
    'SELECT id, name, username, password_hash, role, identity_number, prodi
     FROM users
     WHERE username = ?
     LIMIT 1'
);

$stmt->execute([$username]);
$user = $stmt->fetch();

if (!$user) {
    respond(401, [
        'success' => false,
        'message' => 'NIM atau username tidak terdaftar.'
    ]);
}

// Verifikasi password.
if (!password_verify($password, $user['password_hash'])) {
    respond(401, [
        'success' => false,
        'message' => 'Password yang Anda masukkan salah.'
    ]);
}

// Pastikan role akun valid.
if (!in_array($user['role'], ['mahasiswa', 'dosen', 'admin'], true)) {
    respond(403, [
        'success' => false,
        'message' => 'Jenis akun pada database tidak valid.'
    ]);
}

// Token acak disimpan dalam database sebagai hash, bukan teks asli.
try {
    $token = bin2hex(random_bytes(32));
    $pdo->prepare('DELETE FROM api_sessions WHERE expires_at <= NOW()')->execute();
    $stmt = $pdo->prepare('INSERT INTO api_sessions (token_hash, user_id, expires_at)
        VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 24 HOUR))');
    $stmt->execute([hash('sha256', $token), $user['id']]);
} catch (Throwable $e) {
    error_log($e->getMessage());
    respond(500, ['success' => false, 'message' => 'Gagal membuat sesi. Pastikan migration_upload.sql sudah diimpor.']);
}

unset($user['password_hash']);

$user['id'] = (string)$user['id'];

respond(200, [
    'success' => true,
    'message' => 'Login berhasil.',
    'user' => $user,
    'token' => $token
]);
