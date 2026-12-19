-- StudyPlan: migrasi tambahan, tidak menghapus tabel atau data sebelumnya.
USE studyplan;

CREATE TABLE IF NOT EXISTS task_submission_files (
  submission_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  original_name VARCHAR(255) NOT NULL,
  size_bytes INT UNSIGNED NOT NULL,
  file_content LONGBLOB NOT NULL,
  CONSTRAINT fk_upload_submission FOREIGN KEY (submission_id)
    REFERENCES task_submissions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS api_sessions (
  token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  expires_at DATETIME NOT NULL,
  INDEX idx_sessions_user (user_id),
  INDEX idx_sessions_expiry (expires_at),
  CONSTRAINT fk_sessions_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;
