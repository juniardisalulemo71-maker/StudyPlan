<?php
// Email OTP melalui cURL SMTP bawaan PHP, tanpa Composer/PHPMailer.

function normalizeRegistrationEmail($input): ?string {
    if (!is_string($input)) return null;
    $email = strtolower(trim($input));
    // Tolak karakter pemisah/header dan email berformat tidak wajar untuk mail().
    if (strlen($email) > 254 || preg_match('/[\r\n,;<>"\\\\]/', $email) ||
        !filter_var($email, FILTER_VALIDATE_EMAIL)) {
        return null;
    }
    return $email;
}

function emailIsRegistered(PDO $pdo, string $email): bool {
    $stmt = $pdo->prepare('SELECT 1 FROM user_emails WHERE email = ? LIMIT 1');
    $stmt->execute([$email]);
    return (bool)$stmt->fetchColumn();
}

function loadStudyPlanMailConfig(): array {
    $file = getenv('STUDYPLAN_MAIL_CONFIG') ?: dirname(__DIR__, 2) . '/studyplan_mail_config.php';
    if (!is_file($file)) throw new RuntimeException('File studyplan_mail_config.php tidak ditemukan.');
    $config = require $file;
    if (!is_array($config)) throw new RuntimeException('Format konfigurasi tidak valid.');
    $email = normalizeRegistrationEmail($config['from_email'] ?? null);
    $password = str_replace(' ', '', (string)($config['app_password'] ?? ''));
    if ($email === null || !preg_match('/^[a-zA-Z0-9]{16}$/D', $password)) {
        throw new RuntimeException('Isi email pengirim dan App Password Gmail 16 karakter.');
    }
    if (!function_exists('curl_init') || !in_array('smtps', curl_version()['protocols'] ?? [], true)) {
        throw new RuntimeException('PHP cURL belum aktif atau tidak mendukung SMTPS.');
    }
    return ['from_email' => $email, 'app_password' => $password];
}

function sendStudyPlanVerificationCode(array $config, string $email, string $otp): void {
    $recipient = normalizeRegistrationEmail($email);
    $sender = normalizeRegistrationEmail($config['from_email'] ?? null);
    if ($recipient === null || $sender === null || !preg_match('/^[0-9]{6}$/D', $otp)) {
        throw new InvalidArgumentException('Data pengiriman email tidak valid.');
    }
    $message = implode("\r\n", [
        'Date: ' . date(DATE_RFC2822),
        'From: StudyPlan <' . $sender . '>',
        'To: <' . $recipient . '>',
        'Subject: Kode verifikasi registrasi StudyPlan',
        'MIME-Version: 1.0',
        'Content-Type: text/plain; charset=UTF-8',
        '',
        'Kode verifikasi StudyPlan Anda: ' . $otp,
        'Kode berlaku 10 menit dan hanya dapat digunakan satu kali.',
        'Jangan berikan kode ini kepada orang lain.',
        '',
    ]);
    $offset = 0;
    $ch = curl_init('smtps://smtp.gmail.com:465');
    if ($ch === false) throw new RuntimeException('Gagal menyiapkan cURL.');
    try {
        $options = [
            CURLOPT_USERNAME => $sender,
            CURLOPT_PASSWORD => $config['app_password'],
            CURLOPT_MAIL_FROM => '<' . $sender . '>',
            CURLOPT_MAIL_RCPT => ['<' . $recipient . '>'],
            CURLOPT_UPLOAD => true,
            CURLOPT_INFILESIZE => strlen($message),
            CURLOPT_READFUNCTION => static function ($handle, $stream, $length) use ($message, &$offset) {
                $chunk = substr($message, $offset, $length);
                $offset += strlen($chunk);
                return $chunk;
            },
            CURLOPT_CONNECTTIMEOUT => 10,
            CURLOPT_TIMEOUT => 30,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_SSL_VERIFYPEER => true,
            CURLOPT_SSL_VERIFYHOST => 2,
            CURLOPT_USE_SSL => CURLUSESSL_ALL,
            CURLOPT_PROXY => '',
            CURLOPT_VERBOSE => false,
        ];
        if (!curl_setopt_array($ch, $options)) {
            throw new RuntimeException('Gagal mengatur pengiriman SMTP.');
        }
        if (curl_exec($ch) === false) {
            throw new RuntimeException('Pengiriman SMTP gagal; kode cURL ' . curl_errno($ch));
        }
    } finally {
        curl_close($ch);
    }
}
