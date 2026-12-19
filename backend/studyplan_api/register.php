<?php
require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, ['success' => false, 'message' => 'Metode tidak diizinkan.']);
}

$d = bodyJson();
$name = is_string($d['name'] ?? null) ? trim($d['name']) : '';
$password = is_string($d['password'] ?? null) ? $d['password'] : '';
$role = is_string($d['role'] ?? null) ? $d['role'] : '';
$identity = is_string($d['identity_number'] ?? null) ? trim($d['identity_number']) : '';
$prodi = is_string($d['prodi'] ?? null) ? trim($d['prodi']) : '';
$email = is_string($d['email'] ?? null) ? strtolower(trim($d['email'])) : '';

if ($name === '' || $identity === '' || $password === '') {
    respond(422, ['success' => false, 'message' => 'Nama, NIM/NIDN/NUPTK, dan password wajib diisi.']);
}
if (!in_array($role, ['mahasiswa', 'dosen'], true)) {
    respond(403, ['success' => false, 'message' => 'Registrasi administrator tidak tersedia melalui halaman publik.']);
}
if ($role === 'mahasiswa' && $prodi === '') {
    respond(422, ['success' => false, 'message' => 'Program studi wajib diisi.']);
}
if (strlen($email) > 254 || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
    respond(422, ['success' => false, 'message' => 'Masukkan alamat email yang valid.']);
}
if (!preg_match('/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/D', $password)) {
    respond(422, ['success' => false, 'message' =>
        'Password minimal 8 karakter dan harus berisi huruf besar, huruf kecil, angka, serta karakter khusus.']);
}

try {
    // Username login tetap berupa NIM untuk mahasiswa dan NIDN/NUPTK untuk dosen.
    // Simpan akun dan email secara atomik, sehingga tidak tersisa akun tanpa email
    // jika penyimpanan email gagal.
    $pdo->beginTransaction();

    $stmt = $pdo->prepare('SELECT 1 FROM user_emails WHERE email = ? LIMIT 1');
    $stmt->execute([$email]);
    if ($stmt->fetchColumn()) {
        $pdo->rollBack();
        respond(409, ['success' => false, 'message' => 'Email sudah terdaftar.']);
    }

    $stmt = $pdo->prepare('INSERT INTO users
        (name, username, password_hash, role, identity_number, prodi)
        VALUES (?, ?, ?, ?, ?, ?)');
    $stmt->execute([
        $name,
        $identity,
        password_hash($password, PASSWORD_DEFAULT),
        $role,
        $identity,
        $role === 'mahasiswa' ? $prodi : null
    ]);

    $userId = $pdo->lastInsertId();
    // Email hanya diperiksa format dan keunikannya; tidak ada klaim verifikasi.
    $stmt = $pdo->prepare('INSERT INTO user_emails (user_id, email, verified_at)
        VALUES (?, ?, NULL)');
    $stmt->execute([$userId, $email]);

    $pdo->commit();
    respond(201, ['success' => true, 'message' => 'Registrasi berhasil. Silakan login.']);
} catch (PDOException $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    if ($e->getCode() === '23000') {
        respond(409, ['success' => false, 'message' => 'Email atau NIM/NIDN/NUPTK sudah terdaftar.']);
    }
    error_log('StudyPlan registration: ' . $e->getMessage());
    respond(500, ['success' => false, 'message' =>
        'Registrasi gagal. Periksa database dan migration_email_tanpa_otp.sql.']);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    error_log('StudyPlan registration failed: ' . get_class($e));
    respond(500, ['success' => false, 'message' => 'Registrasi gagal. Coba lagi.']);
}
