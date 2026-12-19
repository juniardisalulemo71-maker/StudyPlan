-- StudyPlan: tambahan email terverifikasi. Tidak mengubah/menghapus tabel lama.
USE studyplan;
CREATE TABLE IF NOT EXISTS user_emails (
  user_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  email VARCHAR(254) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
  verified_at DATETIME NOT NULL,
  UNIQUE KEY uq_user_emails_email (email),
  CONSTRAINT fk_user_emails_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS email_verification_codes (
  email VARCHAR(254) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
  challenge_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
  code_hash VARCHAR(255) NULL,
  expires_at DATETIME NULL,
  attempts TINYINT UNSIGNED NOT NULL DEFAULT 0,
  sent_ok TINYINT(1) NOT NULL DEFAULT 0,
  last_sent_at DATETIME NULL,
  window_started_at DATETIME NULL,
  send_count TINYINT UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB;
