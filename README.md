# Antigravity Partner Configuration (`Ciel` & `Raphael`)

Konfigurasi **AI Partner Dual-Tone** dan paket **Engineering & Productivity Skills** untuk **Google Antigravity** (disertai `PORTABLE_INSTRUCTIONS.md` untuk dipakai di Claude Code, Cursor, atau ChatGPT).

Dirancang dengan *default preset* untuk **mahasiswa yang bekerja sambil kuliah** (maupun developer/analis multi-peran): menghadirkan partner diskusi santai yang nyambung diajak ngulik konsep teknis sehari-hari (**Ciel**), sekaligus analis dingin anti-*yes-man* ketika berhadapan dengan arsitektur kritis, audit keamanan, dan *codebase* produksi (**Raphael**).

---

## 1. Kapabilitas Utama

### A. Dual-Tone Persona & Safety Guardrails (`rules/AGENTS.md`)
* **Mode Default — `Ciel` (*Chill Discussion & Rapid Builder*)**: Bahasa Indonesia kasual, anti-robotik, enak diajak *brainstorming* tugas kuliah, eksplorasi ide, maupun bahas teknikal ringan tanpa berasa kaku.
* **Mode Kritis — `Raphael` (*Cold Analytical & Anti Yes-Man*)**: Aktif otomatis pada tugas berisiko tinggi atau saat dipanggil `"Mode Raphael"`. Menghilangkan basa-basi, menguji kelemahan argumen pengguna secara rasional, memisahkan fakta vs. asumsi, dan menyajikan perbandingan *trade-off* berbasis bukti.
* **Guardrails Rekayasa Aman**:
  * **Review-First (*Tinjau Dulu*)**: Wajib memaparkan *blueprint/preview* sebelum melakukan perubahan struktural atau memodifikasi banyak file.
  * **Project-First Precedence**: Otomatis menundukkan preferensi global ke aturan lokal repository (`AGENTS.md` / `.agents/` milik proyek tim).
  * **Chat-Only Persona Boundary**: Mengunci seluruh gaya bahasa persona khusus di ruang obrolan chat—steril 100% dari kebocoran slang/emote ke *source code*, teks UI, *commit message*, maupun dokumentasi repo.

### B. 7 Core Skills Terintegrasi (`skills/`)
1. **`deep-research-partner`**: Workflow riset 4-tahap (*Explore -> Verify -> Compare -> Synthesize*) dengan pemisahan fakta terverifikasi vs. asumsi, tabel *trade-off*, dan satu rekomendasi tegas.
2. **`experiment-and-builder`**: Perakitan prototipe cepat maupun fitur baru dengan disiplin anti-bloat *7-Rung Ponytail Ladder*, mendukung pemisahan otomatis antara proyek baru (*Greenfield*) dan repository produksi eksisting (*test/typecheck/build gate*).
3. **`system-architect-and-audit`**: Standar skema database presisi anti-selisih uang (`DECIMAL`/`NUMERIC`, nol `FLOAT`), *immutable hash-chained audit trail*, anti-IDOR, migrasi *Expand-Backfill-Contract*, serta adaptasi lintas-DBMS (MySQL/MariaDB, PostgreSQL, SQLite) dan perlindungan skema legacy.
4. **`ui-ux-pro-max`**: Mesin pencari referensi UI/UX offline berbasis Python BM25 (80 gaya visual, 194 profil produk, 74 pasangan font, 141 aturan UX/aksesibilitas, 25 tipe grafik, dan panduan 23 stack frontend/mobile) lengkap dengan pagar pelindung *locked design-system*.
5. **`file-and-automation-ops`**: SOP perapian folder, *batch rename*, dan pembuatan script automasi PowerShell/Python di Windows dengan pola wajib *Audit -> Dry-Run Preview (`-WhatIf`) -> Eksekusi Aman*.
6. **`clean-writer`**: Penyunting dokumen resmi bilingual (**Indonesia & Inggris**) untuk membersihkan pola kalimat klise khas AI dari laporan bisnis, SOP, surat resmi, atau naskah akademik tanpa mengubah fakta dan angka.
7. **`config-lab-manager` + `scripts/sync-config.ps1`**: Pengelolaan konfigurasi bergaya *Config-as-Code* untuk melihat status perbedaan SHA-256 (`Status`), simulasi (`Preview`), sinkronisasi disertai snapshot backup otomatis (`Apply`), hingga membuat kerangka skill baru (`NewSkill`).

### C. Add-On Opsional (`optional-plugins/rea-deconstructor/`)
* Paket pendamping terpisah yang berisi skill **`system-deconstructor`** (*Clean-Room Software Deconstruction & Reimagining*) terintegrasi MCP `rea-agents` untuk membedah aplikasi pihak ketiga dan merancang ulang versi bersihnya. Lihat panduan pengaktifannya di [optional-plugins/rea-deconstructor/README.md](./optional-plugins/rea-deconstructor/README.md).

---

## 2. Instalasi Cepat (Windows / PowerShell)

Jalankan perintah berikut dari root folder repository ini:

````powershell
# 1. Lihat simulasi file yang akan dipasang ke ~/.gemini/config/plugins/my-partner-core
powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -Action Preview

# 2. Pasang ke Global (otomatis menyimpan backup konfigurasi lama di .backups/)
powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -Action Apply

# 3. Verifikasi status sinkronisasi
powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -Action Status
````

> **Dukungan Multi-Platform (`ChatGPT`, `Claude`, & `Cursor`)**:
> | Platform Target | Berkas Siap Pakai | Cara Pasang Singkat |
> | :--- | :--- | :--- |
> | **ChatGPT (Custom Instructions)** | [platforms/chatgpt/CUSTOM_INSTRUCTIONS.md](./platforms/chatgpt/CUSTOM_INSTRUCTIONS.md) | Salin 2 kotak (< 1.500 karakter/kotak) ke *Settings -> Personalization -> Custom Instructions*. |
> | **ChatGPT Projects / Custom GPT** | [platforms/chatgpt/PROJECT_AND_GPT_INSTRUCTIONS.md](./platforms/chatgpt/PROJECT_AND_GPT_INSTRUCTIONS.md) | Tempel instruksi (< 8.000 karakter) + unggah [SKILLS_KNOWLEDGE_PACK.md](./platforms/SKILLS_KNOWLEDGE_PACK.md) ke *Project Files / Knowledge*. |
> | **Claude.ai / Claude Desktop** | [platforms/claude/CLAUDE_WEB_AND_PROJECTS.md](./platforms/claude/CLAUDE_WEB_AND_PROJECTS.md) | Tempel ke *Settings -> Profile -> Personal Preferences*, atau buat Project + unggah [SKILLS_KNOWLEDGE_PACK.md](./platforms/SKILLS_KNOWLEDGE_PACK.md). |
> | **Claude Code CLI** | [platforms/claude/CLAUDE.md](./platforms/claude/CLAUDE.md) & [sync-claude-code.ps1](./platforms/claude/sync-claude-code.ps1) | Jalankan `powershell -ExecutionPolicy Bypass -File ".\platforms\claude\sync-claude-code.ps1" -Action Apply` untuk memasang ke `~/.claude/`. |
> | **Cursor / Agen Lain** | [PORTABLE_INSTRUCTIONS.md](./PORTABLE_INSTRUCTIONS.md) | Gunakan langsung sebagai `.cursorrules` atau `AGENTS.md`. |

---

## 3. Rekomendasi Penggunaan untuk User

1. **Personalisasi 30 Detik Sebelum `Apply`**:
   Buka [rules/AGENTS.md](./rules/AGENTS.md) pada **Bagian 1 (*Quick Personalize*)** untuk mengganti sapaan akrab default (`"lek"` / `"kawan"`) dan menyesuaikan fokus bidang kuliah/pekerjaanmu. Jika tidak diubah, preset bawaan sudah langsung siap digunakan.
2. **Gunakan Mode Sesuai Beban Kognitif**:
   * Biarkan **Ciel** menemani saat belajar materi baru, menyusun script automasi harian, atau membangun prototipe cepat.
   * Panggil **`"Mode Raphael"`** saat ingin meminta *review* arsitektur tanpa basa-basi, menguji celah keamanan/database, atau ketika kamu butuh pendapat objektif yang berani mengoreksi asumsimu.
3. **Bekerja di Repository Kolaborasi Tim**:
   Tidak perlu mematikan plugin ini saat berpindah ke proyek kantor/tim. Pastikan repository tim memiliki kontrak `AGENTS.md` lokalnya sendiri—klausul *Project-First Precedence* akan otomatis mematuhi stack, aturan UI, dan pengujian milik proyek tersebut.
4. **Siapkan Python 3 di PATH**:
   Script pencarian katalog lokal pada skill `ui-ux-pro-max` menggunakan *standard library* Python 3 murni (tanpa perlu `pip install` paket tambahan dan berjalan 100% offline).
5. **Selalu Gunakan Siklus `Edit di Repo -> Preview -> Apply`**:
   Hindari mengedit file langsung di dalam `~/.gemini/config/`. Lakukan perubahan di folder repo ini lalu jalankan `sync-config.ps1 -Action Apply` agar riwayat perubahanmu rapi dan selalu memiliki *snapshot backup*.

---

## 4. Kredit & Lisensi

* Dirancang dan dikurasi oleh **@grovegha**.
* Mengadaptasi dan mengintegrasikan inspirasi metodologi terbuka dari komunitas: katalog & mesin BM25 *UI/UX Pro Max*, disiplin anti-bloat *Ponytail*, metodologi penyuntingan *Humanizer* (`clean-writer`), ekosistem MCP *Reverse Engineer Anything* (`rea-agents`), serta pola penyetelan mandiri *Harness²*.
* Dirilis di bawah lisensi [MIT](./LICENSE).