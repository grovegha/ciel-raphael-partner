# System Architecture & Audit — Core Patterns (`patterns.md`)

Gunakan pola arsitektur berikut saat merancang atau membangun database, backend, sistem operasional, atau modul keuangan/audit.

---

## 1. Skema Tabel Transaksi & Keuangan Presisi
* **Gunakan `DECIMAL` / `NUMERIC` atau `BIGINT` satuan terkecil**, jangan pernah `FLOAT`.
* **Simpan waktu dalam UTC (`TIMESTAMPTZ`)**; konversi ke zona waktu lokal (`Asia/Jakarta` / WIB) hanya pada lapisan tampilan/ekspor laporan.
* **Pisahkan `id` internal dan kode referensi bisnis**:
  * PostgreSQL: `UUID v7` (*time-ordered* agar lokalitas B-tree terjaga) atau `BIGINT GENERATED ALWAYS AS IDENTITY`.
  * MySQL / InnoDB: Wajib `BIGINT UNSIGNED AUTO_INCREMENT` atau `UUID v7` biner terurut (hindari `UUID v4` acak sebagai *clustered PK* karena memicu *page split* parah).
  * Tambahkan kolom nomor dokumen bisnis yang tidak boleh diedit ulang setelah *posted* (misal `invoice_number` unik per `company_id`).

```sql
CREATE TABLE journal_entries (
    id              UUID PRIMARY KEY,                 -- Gunakan UUID v7 (time-ordered)
    company_id      UUID NOT NULL REFERENCES companies(id),
    entry_number    VARCHAR(50) NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT', 'POSTED', 'VOID')),
    amount_idr      NUMERIC(19, 2) NOT NULL CHECK (amount_idr >= 0),
    idempotency_key VARCHAR(100) NOT NULL,
    created_by      UUID NOT NULL REFERENCES users(id),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (company_id, entry_number),
    UNIQUE (company_id, idempotency_key)
);

CREATE INDEX idx_journal_entries_company_created ON journal_entries (company_id, created_at DESC);
CREATE INDEX idx_journal_entries_created_by ON journal_entries (created_by);
```

---

## 2. Immutable Audit Trail (Jejak Audit Anti-Manipulasi)
Untuk sistem akuntansi, persetujuan operasional, inventori, atau perubahan hak akses:
* Tabel `audit_logs` bersifat **append-only** (akun aplikasi hanya diberi hak `INSERT` dan `SELECT`, tanpa `UPDATE` maupun `DELETE`).
* Untuk integritas tinggi, tambahkan rantai hash (`prev_hash` + `entry_hash` SHA-256) sehingga penghapusan atau pengubahan baris di tengah tabel langsung terdeteksi saat audit.

```python
import hashlib, json
from datetime import datetime, timezone

def compute_audit_hash(prev_hash: str, payload: dict) -> str:
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(f"{prev_hash}|{canonical}".encode("utf-8")).hexdigest()
```

Data minimum yang wajib tercatat di setiap entri audit:
* `company_id` (isolasi entitas), `actor_id`, `action` (`CREATE`, `UPDATE`, `VOID`, `APPROVE`, `EXPORT`), `resource_type`, `resource_id`, `diff_before` (JSONB), `diff_after` (JSONB), `ip_address`, `created_at` (UTC).

---

## 3. Otorisasi Berlapis & Isolasi Entitas (Anti-IDOR)
Jangan pernah mengambil data hanya berdasarkan `id` dokumen. Selalu ikat query langsung dengan `company_id` dan hak akses pengguna aktif:

```sql
-- BENAR: Filter kepemilikan entitas langsung di dalam klausa WHERE
SELECT * FROM invoices
WHERE id = $1 AND company_id = $2 AND deleted_at IS NULL;
```

* Semua sesi cookie web wajib memakai atribut `HttpOnly; Secure; SameSite=Strict` (atau `Lax` dengan proteksi CSRF eksplisit pada `POST`/`PUT`/`PATCH`/`DELETE`).
* Rahasia (`API_KEY`, `DB_PASSWORD`, `JWT_SECRET`) hanya boleh dibaca dari *environment variables* yang tidak pernah di-commit ke Git.

---

## 4. Pola Migrasi Database Aman (*Expand → Backfill → Contract*)
Saat mengubah struktur tabel yang sudah berisi data produksi:
1. **Expand**: Tambahkan kolom baru sebagai `NULL`-able terlebih dahulu (instan, tanpa mengunci tabel).
2. **Backfill**: Isi nilai lama secara bertahap per *batch* (misal 5.000–10.000 baris per transaksi) di luar beban puncak.
3. **Contract**: Setelah seluruh baris terisi dan kode aplikasi baru berjalan stabil, baru pasang constraint `NOT NULL` atau hapus kolom lama dengan rencana *rollback* & backup terverifikasi.

---

## 5. Sanitasi PII pada Log & Analitik
* Jangan pernah menulis kata sandi, token sesi, NIK, nomor rekening lengkap, atau nomor kartu ke dalam file log aplikasi maupun properti event analitik.
* Gunakan ID pengguna anonim/internal pada event pelacakan, dan lakukan *redaction* (`[REDACTED]`) pada middleware logger.
