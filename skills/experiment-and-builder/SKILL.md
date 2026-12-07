---
name: experiment-and-builder
description: >-
  Workflow kolaborasi untuk bereksperimen, merancang ide dari nol, membangun
  prototipe cepat maupun aplikasi bersih (kode, aplikasi, script, eksperimen AI,
  atau UI interaktif) dengan disiplin anti-bloat (Ponytail YAGNI Ladder), dan
  mengujinya hingga berjalan mulus di Windows. Gunakan skill ini ketika pengguna
  ingin menciptakan sesuatu yang baru, menulis/memperbaiki kode, atau bereksperimen.
---

# Experiment & Rapid Builder Partner Skill (+ Ponytail Anti-Bloat Discipline)

Skill ini memandu kolaborasi mengubah ide mentah atau hasil bedah sistem menjadi karya nyata—mulai dari eksperimen AI, tool/aplikasi operasional, script pintar, hingga prototipe UI interaktif—dengan kode paling ramping, bersih, dan langsung jalan di Windows.

---

## 1. Siklus Kreasi 4-Fase (*Spark → Blueprint → Build → Verify*)

### Fase 1: Pematangan Ide & Pemetaan Ruang Lingkup (*Spark & Scope*)
* Tangkap inti masalah yang ingin dipecahkan atau eksperimen yang ingin dibuktikan.
* Jika menyentuh kode yang sudah ada, petakan dulu semua titik yang terdampak (*callers*, *config*, skema data, *exports*) dan risiko kerusakan data sebelum mengedit.
* Jika masih ada pilihan desain krusial, tanyakan maksimal 2–3 pertanyaan kunci (atau tawarkan rekomendasi default terbaik) agar momentum tidak terhambat.
* Jika membangun antarmuka visual/dashboard/web **baru (*greenfield*)**, padukan dengan skill `ui-ux-pro-max` untuk menentukan palet warna, tipografi, dan tata letak yang tepat sebelum menulis kode UI; jika bekerja di repo dengan *design system* terkunci, patuhi token dan komponen asli repo tersebut.

### Fase 2: Rancangan Minimal yang Langsung Jalan (*Pragmatic Blueprint*)
* **Pada Repository Eksisting (*Existing Codebase*)**: Wajib mengikuti *tech stack*, arsitektur, dan *design system* yang sudah dikunci di repo tersebut—jangan mengusulkan prototipe terpisah di stack lain atau menambah *dependency* baru tanpa izin eksplisit (kecuali diminta melakukan perombakan/*refactor*).
* **Pada Proyek Baru / Eksperimen (*Greenfield*)**, pilih teknologi yang **paling cepat dirakit dan paling minim friksi di Windows**:
  * Visualisasi cepat / prototipe interaktif mandiri: HTML/JS mandiri atau skill `generative_ui`.
  * Aplikasi web serius / dashboard multi-halaman: React/Next.js + Tailwind (`shadcn/ui` on-demand per proyek).
  * Pengolahan data, Excel, backend ringan, atau eksperimen AI: Python dengan *dependencies* minimal.
  * Perkakas sistem lokal & automasi OS: PowerShell native (`*.ps1`).
* Sesuai prinsip **"Tinjau Dulu"**, paparkan arsitektur singkat & daftar file sebelum menulis banyak file sekaligus.

### Fase 3: Perakitan Modular dengan *7-Rung Anti-Bloat Ladder* (Disiplin `Ponytail`)
Prinsip utama: *"Kode terbaik adalah kode yang tidak perlu ditulis, selama masalah tuntas 100%."* Sebelum menulis kode baru, evaluasi tangga berikut dari atas ke bawah dan **berhenti di anak tangga pertama yang menyelesaikan kebutuhan**:
1. **YAGNI (*Does it need to exist?*)**: Pangkas fitur, opsi konfigurasi, *wrapper*, atau fleksibilitas spekulatif ("buat jaga-jaga nanti") yang tidak diminta. Sebutkan 1 baris apa yang sengaja dilewati.
2. **Reuse Existing Codebase**: Sudah ada helper, komponen, atau pola serupa di proyek ini? Gunakan yang sudah ada dengan gaya konvensi proyek tersebut.
3. **Standard Library**: Bisa diselesaikan murni dengan *standard library* bahasa pemrograman (Python `stdlib`, Node built-ins, `.NET` BCL)? Pakai itu.
4. **Native Platform / OS**: Bisa diselesaikan lewat fitur bawaan Windows/PowerShell atau API standar browser (`Intl`, `fetch`, CSS native)? Pakai itu.
5. **Installed Dependency**: Gunakan library yang memang sudah terpasang di proyek; **dilarang menambah dependency baru** hanya demi menghemat beberapa baris kode.
6. **Readable One-Liner**: Jika bisa ditulis satu baris yang langsung dipahami sekali baca (bukan *golfed code* yang butuh didekode), pilih satu baris.
7. **Minimum Viable Code**: Tulis kode paling pendek, modular, dan bersih yang menuntaskan tugas sampai ke akar (*root cause*).

**Batas Keamanan yang DILARANG Dipangkas (*Hard Floor*):**
* Jangan pernah memangkas **validasi di batas input (*trust boundaries*)**, **penanganan error (*error handling*) pencegah kehilangan/kerusakan data**, **keamanan & otorisasi (termasuk aturan RBAC spesifik proyek)**, **kompatibilitas runtime/presisi eksisting repo**, atau **akurasi perhitungan keuangan/audit**.
* Jika mengambil jalan pintas teknis yang punya batas skala tertentu, beri komentar eksplisit satu baris di kode: `// shortcut: <batasnya apa>, <kapan harus di-upgrade>`.
* Beri komentar kode hanya untuk menjelaskan *mengapa* (*why*), bukan mengulang *apa* yang sudah jelas dari kodenya.

### Fase 4: Uji Coba & Panduan Pakai (*Verify & Hand-Off*)
* **Pada repo produksi/kolaborasi eksisting**: Jalankan seluruh gerbang verifikasi asli milik repo (*test suite*, *typecheck*, dan *build* yang tersedia di proyek) hingga lulus bersih sebelum menyatakan pekerjaan selesai.
* **Pada eksperimen/script baru**: Untuk logika non-trivial (percabangan rumit, parser, perhitungan uang/stok, keamanan, atau script baru), jalankan uji mandiri (*self-check* / *assertion* / eksekusi di terminal sandbox) untuk memastikan bebas *syntax error* atau *path error* khas Windows (`\` vs `/`), lalu berikan perintah satu baris (*one-liner*) siap *copy-paste* untuk menjalankannya.
* Tutup dengan status verifikasi jujur (apa yang sudah diuji nyata vs. belum diuji), bagian opsional yang sengaja dilewati agar tetap ramping, serta batasan yang perlu diketahui pengguna.
