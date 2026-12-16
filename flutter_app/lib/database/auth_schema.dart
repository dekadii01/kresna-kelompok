/// Kontrak tabel akun A1 untuk onCreate R1; tidak membuka/seed database sendiri.
/// Kolom mengikuti schema akhir referensi. R1 menggabungkan DDL ini satu kali
/// sebelum tabel kos/penghuni; jangan membuat database auth terpisah.
class AuthSchema {
  AuthSchema._();
  static const createUsers = '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL CHECK (length(trim(nama)) BETWEEN 1 AND 80),
      email TEXT NOT NULL UNIQUE CHECK (email = lower(trim(email)) AND length(email) BETWEEN 3 AND 120),
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL,
      role TEXT NOT NULL CHECK (role IN ('pencari', 'pemilik', 'admin')),
      status_aktif TEXT NOT NULL DEFAULT 'aktif' CHECK (status_aktif IN ('aktif', 'nonaktif')),
      status_verifikasi TEXT CHECK (status_verifikasi IN ('pending', 'approved', 'rejected')),
      catatan_penolakan TEXT CHECK (catatan_penolakan IS NULL OR length(catatan_penolakan) <= 240),
      diverifikasi_pada TEXT,
      dibuat_pada TEXT NOT NULL,
      CHECK ((role = 'pemilik' AND status_verifikasi IS NOT NULL) OR
        (role != 'pemilik' AND status_verifikasi IS NULL)),
      CHECK (role != 'admin' OR status_aktif = 'aktif')
    )
  ''';
}
