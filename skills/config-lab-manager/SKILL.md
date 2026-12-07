---
name: config-lab-manager
description: >-
  Panduan mengelola laboratorium konfigurasi di workspace Configuration Lab,
  menambah/mengedit skill dan rules baru, menyinkronkan ke global
  (~/.gemini/config/plugins/my-partner-core), serta bersinergi dengan framework
  Harness2 (Propose-Probe-Compose & EXPERIENCE.md).
---

# Configuration Lab Manager Skill

Skill ini digunakan setiap kali pengguna ingin menambah skill baru, memodifikasi aturan kepribadian (`AGENTS.md`), memeriksa status sinkronisasi konfigurasi lokal vs. global, atau melakukan *tuning* konfigurasi agen.

---

## 1. Arsitektur Configuration Lab (Multi-Plugin)

Seluruh konfigurasi kustom dikembangkan dan disimpan terlebih dahulu di repository Configuration Lab ini sebelum dipasang ke global:
* **Workspace Sumber (*Source of Truth*)**: Root folder repository ini
  * Root folder mengelola plugin utama **`my-partner-core`** (`rules/`, `skills/`, `plugin.json`, serta opsional `mcp_config.json` & `hooks.json`).
  * Subfolder `plugins/<nama-plugin>/` mengelola plugin pendamping modular yang aktif ikut disinkronkan (sedangkan `optional-plugins/` menyimpan plugin tambahan yang bisa dipindahkan ke `plugins/` bila dibutuhkan).
* **Target Deployment Global**: `$HOME/.gemini/config/plugins/<nama-plugin>`

Dengan pola ini:
1. Pengguna selalu bisa **meninjau dan mengedit** semua file konfigurasi dengan nyaman di satu workspace.
2. Perubahan tidak akan merusak pengaturan global sebelum disinkronkan secara sadar lewat script `scripts/sync-config.ps1` (`-Action Status`, `Preview`, `Apply`, `Remove`, `NewSkill`, dengan opsi `-PluginTarget All|<nama-plugin>`).

---

## 2. Cara Menambah Skill Baru Kapan Saja

Setiap kali pengguna ingin membuat skill baru:

1. **Buat Kerangka Skill**:
   Jalankan script pembantu dari root repository ini untuk membuat folder dan template `SKILL.md`:
   ````powershell
   powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -Action NewSkill -SkillName "<nama-skill-kebab-case>" -SkillDescription "<deskripsi kapan skill ini aktif>"
   ````
   *(Atau buat langsung file `skills/<nama-skill>/SKILL.md`).*
2. **Tulis Instruksi Skill yang Efisien (*Progressive Disclosure*)**:
   * Pastikan YAML frontmatter memiliki `name` dan `description` yang spesifik (jelaskan *apa* fungsinya dan *kapan* harus diaktifkan).
   * Isi `SKILL.md` dengan langkah kerja yang jelas, *guardrails* spesifik, dan contoh perintah.
   * Jika skill membutuhkan script pembantu, simpan di `skills/<nama-skill>/scripts/`.
3. **Tinjau & Sinkronkan ke Global**:
   * Jalankan pratinjau perubahan terlebih dahulu:
     ````powershell
     powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -Action Preview
     ````
   * Setelah pengguna setuju, terapkan ke Global:
     ````powershell
     powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -Action Apply
     ````

---

## 3. Siklus Self-Tuning (*Propose -> Probe -> Compose*)

* Saat pengguna mengoreksi perilaku agen atau menemukan alur kerja baru yang terbukti efektif:
  1. Perbarui `rules/AGENTS.md` atau `skills/<nama-skill>/SKILL.md` di workspace Configuration Lab ini.
  2. Jika menggunakan plugin `harness2`, catat pelajarannya ke dalam `EXPERIENCE.md` pada plugin tersebut.
  3. Jalankan `.\scripts\sync-config.ps1 -Action Apply` agar pembaruan langsung aktif di seluruh proyek.