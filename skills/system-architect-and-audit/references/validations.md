# System Architecture & Audit — Validation Gate (`validations.md`)

Gunakan daftar periksa objektif ini saat meninjau desain skema, pull request, script otomasi data, maupun hasil rekonstruksi aplikasi sebelum dinyatakan lulus audit.

---

## 1. Validasi Skema Data & Keuangan
- [ ] **Nol `FLOAT` untuk Uang/Kuantitas Akurat**: Tidak ada kolom `FLOAT`, `DOUBLE`, atau `REAL` untuk harga, saldo, diskon, pajak, kurs, atau takaran stok presisi (semua memakai `DECIMAL`/`NUMERIC` atau `BIGINT`).
- [ ] **Indeks Foreign Key Lengkap**: Setiap kolom relasi (`*_id`) memiliki indeks eksplisit yang sesuai dengan pola query (`WHERE company_id = ...`).
- [ ] **Zona Waktu Konsisten**: Seluruh kolom waktu memakai `TIMESTAMPTZ` (atau konvensi UTC eksplisit di SQLite/MySQL) disertai kolom `created_at` dan `updated_at`.
- [ ] **Idempotensi Transaksi**: Endpoint penulisan transaksi keuangan/stok memiliki kunci unik pencegah *double-submit* (`idempotency_key` atau constraint unik bisnis).
- [ ] **Penanganan Soft-Delete vs. Void**: Jika memakai `deleted_at`, seluruh query baca dan *unique index* sudah memperhitungkan `WHERE deleted_at IS NULL`; untuk buku besar/jurnal, koreksi memakai transaksi pembalik (*void/reversal*), bukan hapus baris.

## 2. Validasi Keamanan & Isolasi Entitas
- [ ] **Parameterisasi Query 100%**: Tidak ada interpolasi variabel langsung ke dalam string SQL atau perintah shell (`Invoke-Expression` / `shell=True` dengan input mentah).
- [ ] **Isolasi Kepemilikan / Multi-PT**: Setiap endpoint baca/ubah/hapus memverifikasi `company_id` dan hak peran pengguna di sisi server (bukan hanya menyembunyikan tombol di UI).
- [ ] **Fail-Secure Error Handling**: Blok `catch` / `except` tidak menelan error diam-diam (*silent failure*) dan tidak memuntahkan *stack trace* / kredensial ke layar pengguna.
- [ ] **Bebas Kredensial Tertanam**: Tidak ada password, token, API key, atau data rahasia perusahaan di dalam file kode maupun riwayat konfigurasi publik.
- [ ] **Rate Limiting & Proteksi Mutasi**: Endpoint login, reset kredensial, dan operasi berat memiliki pembatas laju (*rate limit*) serta proteksi CSRF/Origin yang tepat.

## 3. Validasi Auditabilitas & Migrasi
- [ ] **Jejak Audit Lengkap**: Operasi sensitif mencatat siapa (`actor_id`), kapan (`UTC`), di entitas mana (`company_id`), serta perubahan nilai (`before` -> `after`) secara *append-only*.
- [ ] **Bebas PII Bocor di Log**: Log sistem dan analitik tidak merekam password, token, NIK, atau data pribadi mentah tanpa sanitasi.
- [ ] **Migrasi Reversibel**: Perubahan skema memiliki jalur *rollback* / backup teruji dan tidak mengandung `DROP COLUMN` / `DROP TABLE` destruktif tanpa konfirmasi eksplisit pengguna.
