/// DDL domain A5. R1 memasangnya pada database bersama, bukan saat membuka UI.
class SocialSchema {
  static const favorit = """CREATE TABLE favorit (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    kos_id INTEGER NOT NULL REFERENCES kos(id) ON DELETE CASCADE,
    UNIQUE(user_id, kos_id))""";
  static const ulasan = """CREATE TABLE ulasan (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    kos_id INTEGER NOT NULL REFERENCES kos(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK(rating BETWEEN 1 AND 5),
    komentar TEXT NOT NULL CHECK(length(trim(komentar)) BETWEEN 5 AND 600),
    dibuat_pada TEXT NOT NULL, UNIQUE(user_id, kos_id))""";
}
