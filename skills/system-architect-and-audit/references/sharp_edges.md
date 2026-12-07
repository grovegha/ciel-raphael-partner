# System Architecture & Audit — Sharp Edges (`sharp_edges.md`)

Daftar jebakan kritis (*anti-patterns*) yang paling sering memicu selisih keuangan, kebocoran data antar-entitas, penguncian database produksi, atau celah keamanan fatal.

---

## 1. `float-for-money` (KRITIS — Selisih Pembulatan Keuangan)
* **Situasi**: Menyimpan harga, saldo, pajak, atau nilai transaksi memakai `FLOAT`, `DOUBLE`, `REAL`, atau berhitung langsung dengan `float` biner di JavaScript/Python (`0.1 + 0.2 = 0.30000000000000004`).
* **Dampak**: Rekap laporan bulanan selisih beberapa rupiah/sen dari mutasi rekening, gagal rekonsiliasi audit.
* **Solusi**: Gunakan `Decimal` (`decimal.Decimal` di Python, `NUMERIC(19,2)` di SQL, atau integer rupiah/sen) di seluruh rantai dari database hingga perhitungan backend.

## 2. `idor-missing-tenant-check` (KRITIS — Kebocoran Data Antar-Pengguna / Antar-PT)
* **Situasi**: Endpoint `GET /api/invoices/1042` hanya memeriksa apakah user sudah login, tanpa memeriksa apakah `invoice.company_id` sesuai dengan entitas aktif user tersebut.
* **Dampak**: Pengguna dari satu divisi/entitas cukup mengganti angka ID di URL untuk mengintip atau mengubah dokumen milik entitas lain.
* **Solusi**: Wajib sertakan `company_id` / `owner_id` langsung di klausa `WHERE` database dan terapkan pengujian negatif lintas-akun.

## 3. `sql-string-concatenation` (KRITIS — SQL Injection)
* **Situasi**: Menyusun SQL dengan *f-string*, *template literal* `` `SELECT ... WHERE kode = '${input}'` ``, atau penggabungan string manual, termasuk pada fitur filter/sortir dinamis (`ORDER BY`).
* **Dampak**: Pengambilalihan penuh atau penghapusan isi database.
* **Solusi**: Gunakan *parameterized query* (`$1`, `?`) untuk semua nilai, dan gunakan *strict allowlist* statis untuk nama kolom `ORDER BY`.

## 4. `soft-delete-query-leak` (TINGGI — Data Terhapus Muncul di Laporan)
* **Situasi**: Menggunakan kolom `deleted_at` (*soft delete*), tetapi salah satu query rekap laporan atau pencarian lupa menyertakan `WHERE deleted_at IS NULL` (atau unique constraint gagal saat input ulang kode yang pernah dihapus).
* **Dampak**: Transaksi batal/dihapus ikut terhitung di total omzet/stok; duplikasi kunci membingungkan user.
* **Solusi**: Gunakan Database View (`active_records`), *partial unique index* (`UNIQUE (company_id, code) WHERE deleted_at IS NULL`), atau *query wrapper* terpusat. Untuk akuntansi resmi, utamakan *reversal/void journal* ketimbang menghapus baris.

## 5. `missing-fk-index` (TINGGI — Tabel Terkunci Saat JOIN / DELETE)
* **Situasi**: Membuat `FOREIGN KEY` di PostgreSQL/SQLite tanpa membuat `INDEX` pada kolom anak (*child column*).
* **Dampak**: PostgreSQL tidak otomatis mengindeks kolom FK; saat baris induk dihapus/diperbarui atau di-`JOIN` pada tabel besar, database melakukan *full table scan* dan menahan kunci.
* **Solusi**: Setiap deklarasi `REFERENCES` wajib diikuti pembuatan indeks pada kolom FK tersebut.

## 6. `uuid-v4-clustered-pk` & `enum-same-tx` (TINGGI — Performa & Gagal Migrasi)
* **Situasi**: (a) Memakai `UUID v4` acak sebagai Primary Key di MySQL/InnoDB menyebabkan *B-tree page split* masif; (b) Menjalankan `ALTER TYPE ... ADD VALUE` lalu langsung `INSERT` nilai baru itu dalam satu transaksi PostgreSQL yang sama menyebabkan migrasi gagal.
* **Solusi**: Gunakan `BIGINT` atau `UUID v7` terurut waktu; pisahkan penambahan nilai `ENUM` dan pemakaiannya ke dalam dua file migrasi terpisah.

## 7. `frontend-only-critical-tracking` (TINGGI — Hilangnya Jejak Transaksi)
* **Situasi**: Mencatat keberhasilan pembayaran, persetujuan, atau ekspor data sensitif hanya dari event JavaScript di browser.
* **Dampak**: *Ad-blocker*, koneksi terputus, atau tab ditutup membuat 10–30% catatan hilang sehingga laporan tidak pernah cocok dengan database transaksi.
* **Solusi**: Catat seluruh kejadian operasional/keuangan dan *audit log* langsung di sisi server dalam transaksi yang sama (atau *outbox pattern*).

## 8. `secrets-in-repo-or-client-bundle` (KRITIS — Kebocoran Kredensial)
* **Situasi**: Menaruh API key, connection string database, atau service-account key di dalam kode sumber, commit `.env`, atau memakai prefix publik (`NEXT_PUBLIC_` / `VITE_`) untuk kunci rahasia backend.
* **Dampak**: Kunci terekstrak langsung dari bundle browser atau riwayat Git.
* **Solusi**: Simpan hanya di `.env` lokal yang masuk `.gitignore`, berikan `.env.example` berisi placeholder kosong, dan pisahkan tegas variabel server vs. klien.
