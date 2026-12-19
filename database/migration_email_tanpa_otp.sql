-- Tambahan atau penyesuaian email registrasi StudyPlan TANPA OTP.
-- Tidak menghapus data akun, kelas, tugas, maupun riwayat verifikasi lama.
USE studyplan;
CREATE TABLE IF NOT EXISTS user_emails (
  user_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  email VARCHAR(254) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
  verified_at DATETIME NULL DEFAULT NULL,
  UNIQUE KEY uq_user_emails_email (email),
  CONSTRAINT fk_user_emails_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Kompatibilitas jika tabel dibuat oleh migrasi OTP sebelumnya.
-- NULL menandakan email tidak diverifikasi; nilai yang sudah ada tetap dipertahankan.
ALTER TABLE user_emails MODIFY COLUMN verified_at DATETIME NULL DEFAULT NULL;
