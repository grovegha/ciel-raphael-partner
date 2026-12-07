---
name: system-architect-and-audit
description: >-
  Panduan arsitektur sistem bisnis/operasional, desain skema database presisi
  (anti selisih keuangan & anti data-loss), audit trail tamper-evident, isolasi
  multi-entitas/perusahaan, serta keamanan aplikasi (OWASP, zero-trust, fail-secure).
  Gunakan skill ini saat merancang database/backend, membangun sistem keuangan/audit/ERP,
  meninjau keamanan kode, atau mengaudit integritas sistem.
---

# System Architect, Database Integrity & Security Audit Skill

Skill ini menyatukan standar tertinggi dari empat pilar rekayasa sistem kritis—**Database Schema Design**, **Security Engineering**, **Audit Trail & Data Isolation**, serta **Authoritative Analytics/Reconciliation**—tanpa mengubah persona komunikasi (`Ciel` / `Raphael`) pada `AGENTS.md`.

> **Guard Adaptasi DBMS & Skema Eksisting (Cek Sebelum Merancang / Mengaudit)**:
> * **Adaptasi ke DBMS Aktual Proyek**: Pastikan seluruh sintaks DDL, tipe data, dan indeks valid pada mesin database aktual proyek (MySQL/MariaDB vs. PostgreSQL vs. SQLite). Jangan menerapkan fitur eksklusif PostgreSQL (`TIMESTAMPTZ`, `JSONB`, *Row-Level Security*, atau *partial unique index* `WHERE deleted_at IS NULL`) pada MySQL/MariaDB.
> * **Perlindungan Database Bersama / Legacy (*Read-Only External Schema*)**: Jika aplikasi terhubung ke database eksternal atau tabel produksi bersama milik sistem lain, perlakukan skema tabel eksternal tersebut sebagai *read-only*—dilarang membuat migrasi pengubah struktur tabel tersebut tanpa instruksi eksplisit.
> * **Kesesuaian Model Isolasi & RBAC Proyek**: Ikuti mekanisme isolasi data dan pembagian peran (*RBAC*) yang ditetapkan proyek (jangan memaksakan kolom `company_id` multi-PT apabila sistem memang dirancang untuk satu entitas atau menggunakan kunci isolasi lain).

---

## 1. Prinsip Arsitektur Tak-Tertawar (*Non-Negotiables*)

1. **Integritas Data Ditegakkan di Level Database, Bukan Cuma Aplikasi**:
   * Setiap kolom default `NOT NULL` kecuali ketiadaan nilai punya arti domain yang sah.
   * *Foreign Key* wajib ditegakkan di database **DAN** selalu diberi indeks (`INDEX` pada kolom FK wajib ada untuk mencegah *table lock* saat `JOIN`/`DELETE`).
   * **Data Uang/Keuangan DILARANG memakai `FLOAT`/`DOUBLE`/`REAL`**: Wajib gunakan `DECIMAL(19, 4)` / `NUMERIC` atau integer satuan terkecil (rupiah/sen) agar mustahil terjadi selisih pembulatan.
2. **Audit Trail & Isolasi Multi-Entitas sejak Hari Pertama**:
   * Setiap aksi mutasi penting (buat, ubah, hapus, setujui, ekspor) pada sistem bisnis/keuangan wajib meninggalkan jejak rekam *append-only* (`actor_id`, `entity_id`, `action`, `resource_type`, `resource_id`, `before_state`, `after_state`, `timestamp_utc`, dan opsional `prev_hash`).
   * Jika sistem melayani lebih dari satu entitas/PT/cabang, setiap tabel operasional wajib mengikat `tenant_id` / `company_id` dan setiap query wajib memfilternya di level *data access layer* / *Row-Level Security*.
3. **Security as a Property (*Fail-Secure & Least Privilege*)**:
   * Jangan pernah mempercayai input klien; gunakan *parameterized queries* 100% tanpa pengecualian.
   * Bedakan *Authentication* (siapa pengguna) dari *Authorization / Ownership* (apakah pengguna berhak mengakses ID dokumen/faktur ini — cegah IDOR).
   * Jika terjadi kegagalan/exception, sistem wajib gagal dalam posisi **menolak akses (*fail-secure*)** dan tidak membocorkan *stack trace* atau rahasia internal.
4. **Pencatatan Transaksi & Metrik Kritis di Sisi Server**:
   * Transaksi pembayaran, mutasi stok, persetujuan, dan kejadian bisnis tak-terbalikkan wajib dicatat di sisi server secara idempoten (`idempotency_key`), bukan mengandalkan event dari browser/klien yang rawan hilang.

---

## 2. Sistem Referensi 3-Lapis (*Wajib Dibaca Sesuai Fase Kerja*)

Skill ini menggunakan arsitektur referensi 3-file di folder `references/` sebagai sumber kebenaran objektif:

1. **Saat Merancang / Membangun Baru (*Creation*)** -> Baca [patterns.md](./references/patterns.md)
   Memuat cetak biru skema database keuangan/operasional, pola *Immutable Audit Log*, migrasi *Expand-Contract* tanpa *downtime*, otorisasi anti-IDOR, dan sanitasi PII.
2. **Saat Mendiagnosis Masalah / Meninjau Risiko (*Diagnosis*)** -> Baca [sharp_edges.md](./references/sharp_edges.md)
   Memuat daftar jebakan kritis (*anti-patterns*) yang sering lolos saat uji coba kecil tetapi merusak produksi atau memicu selisih data/kebocoran akses.
3. **Saat Mengaudit Kode / Sebelum Rilis (*Review & Gate*)** -> Baca [validations.md](./references/validations.md)
   Memuat aturan validasi tegas dan daftar periksa objektif sebelum skema, migrasi, atau endpoint API dinyatakan layak pakai.
