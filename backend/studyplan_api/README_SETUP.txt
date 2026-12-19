STUDYPLAN - AUTH REGISTRASI & LOGIN MYSQL

1. Pastikan XAMPP Apache dan MySQL aktif.
2. Buka phpMyAdmin: http://localhost/phpmyadmin
3. Import backend/studyplan_api/schema.sql (membuat database studyplan dan tabel users).
4. Salin folder studyplan_api ke C:/xampp/htdocs/studyplan_api/
5. Periksa backend/studyplan_api/config.php: host, dbname, dbuser, dbpass. Default XAMPP biasanya root tanpa password.
6. Pastikan API bisa diakses: http://localhost/studyplan_api/login.php (GET akan memberi pesan metode tidak diizinkan, itu normal).
7. Di Flutter, lib/services/auth_api.dart memakai baseUrl http://localhost/studyplan_api.
8. Jalankan di terminal project: flutter pub get, dart format lib, flutter analyze, flutter run -d chrome.

REGISTRASI
- Semua akun didaftarkan sendiri melalui tombol Registrasi di halaman login. Tidak ada akun demo yang dibuat otomatis.
- Admin: nama, username bebas, password kuat.
- Dosen: username otomatis memakai NIDN/NUPTK.
- Mahasiswa: username otomatis memakai NIM dan wajib mengisi program studi.
- Password minimal 8 karakter berisi huruf besar, huruf kecil, angka, dan karakter khusus.
- Konfirmasi password harus sama. Jika tidak sama, muncul tulisan merah: password tidak sesuai, dan registrasi tidak dikirim.
- Password disimpan di MySQL dalam bentuk hash password_hash(), bukan teks asli.

CATATAN
- Flutter Web tidak boleh mengakses MySQL langsung. Flutter memanggil PHP API, PHP yang terhubung ke MySQL.
- Pada versi ini akun/login/registrasi memakai MySQL. Modul tugas yang sudah ada masih menyimpan tugas melalui LocalStore/SharedPreferences dan belum dimigrasikan ke tabel MySQL.
- Registrasi role admin terbuka sesuai permintaan; untuk deployment nyata, sebaiknya pendaftaran admin dibatasi atau membutuhkan verifikasi.
- Jika browser memblokir HTTP mixed content/CORS pada deployment, jalankan Flutter dan API pada host yang sama atau atur HTTPS/CORS.
