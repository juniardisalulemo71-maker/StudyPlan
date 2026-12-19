<?php
// Endpoint lama dinonaktifkan: registrasi StudyPlan tidak lagi memakai OTP.
require __DIR__ . '/config.php';
respond(410, [
    'success' => false,
    'message' => 'Registrasi email tanpa OTP. Perbarui aplikasi StudyPlan.'
]);
