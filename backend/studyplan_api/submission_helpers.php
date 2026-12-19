<?php
require_once __DIR__ . '/class_api_helpers.php';

const MAX_SUBMISSION_BYTES = 5 * 1024 * 1024;

// Form pembuatan tugas lama memasukkan tanggal tanpa jam (00:00).
// Perlakukan tanggal tersebut sebagai batas akhir hari.
function effectiveDeadlineSql(string $alias = 't'): string {
    if ($alias !== 't') throw new InvalidArgumentException('Alias tidak valid');
    return "CASE WHEN TIME(t.deadline) = '00:00:00'
        THEN TIMESTAMP(DATE(t.deadline), '23:59:59')
        ELSE t.deadline END";
}

// Hanya menyimpan file non-eksekutabel yang diizinkan.
function readSubmissionFile(): ?array {
    if (!isset($_FILES['submission_file'])) return null;
    $file = $_FILES['submission_file'];
    if (!is_array($file) || !isset($file['error']) || is_array($file['error'])) {
        respond(400, ['success'=>false, 'message'=>'Data file tidak valid.']);
    }
    if ($file['error'] === UPLOAD_ERR_NO_FILE) return null;
    if ($file['error'] !== UPLOAD_ERR_OK) {
        respond(400, ['success'=>false, 'message'=>'Upload gagal. Periksa batas upload PHP (maksimal 5 MB).']);
    }
    $tmp = (string)($file['tmp_name'] ?? '');
    $size = (int)($file['size'] ?? 0);
    if (!is_uploaded_file($tmp) || $size < 1 || $size > MAX_SUBMISSION_BYTES) {
        respond(400, ['success'=>false, 'message'=>'Ukuran file harus 1 byte sampai 5 MB.']);
    }
    $original = basename(str_replace(chr(92), '/', (string)($file['name'] ?? '')));
    $extension = strtolower(pathinfo($original, PATHINFO_EXTENSION));
    if (!in_array($extension, ['pdf', 'docx', 'zip'], true)) {
        respond(400, ['success'=>false, 'message'=>'Format yang diizinkan: PDF, DOCX, ZIP.']);
    }
    $stem = preg_replace('/[^A-Za-z0-9_-]+/', '_', pathinfo($original, PATHINFO_FILENAME));
    $name = substr(trim((string)$stem, '_-'), 0, 180);
    if ($name === '') $name = 'tugas';
    $name .= '.' . $extension;
    $bytes = file_get_contents($tmp);
    if ($bytes === false || strlen($bytes) !== $size) {
        respond(400, ['success'=>false, 'message'=>'File tidak dapat dibaca.']);
    }
    $isPdf = strncmp($bytes, '%PDF-', 5) === 0;
    $isZip = in_array(substr($bytes, 0, 4), ["PK\x03\x04", "PK\x05\x06"], true);
    if (($extension === 'pdf' && !$isPdf) || ($extension !== 'pdf' && !$isZip)) {
        respond(400, ['success'=>false, 'message'=>'Isi file tidak sesuai dengan ekstensi.']);
    }
    if ($extension === 'docx') {
        if (!class_exists('ZipArchive')) {
            respond(500, ['success'=>false, 'message'=>'Aktifkan ekstensi zip PHP untuk menerima DOCX.']);
        }
        $zip = new ZipArchive();
        if ($zip->open($tmp) !== true) {
            respond(400, ['success'=>false, 'message'=>'Dokumen DOCX tidak valid.']);
        }
        $valid = $zip->locateName('[Content_Types].xml') !== false
            && $zip->locateName('word/document.xml') !== false;
        $zip->close();
        if (!$valid) respond(400, ['success'=>false, 'message'=>'Dokumen DOCX tidak valid.']);
    }
    return ['name'=>$name, 'size'=>$size, 'bytes'=>$bytes];
}

function rollbackAndRespond(PDO $pdo, int $status, string $message): void {
    if ($pdo->inTransaction()) $pdo->rollBack();
    respond($status, ['success'=>false, 'message'=>$message]);
}
