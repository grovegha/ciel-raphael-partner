---
name: system-deconstructor
description: >-
  Workflow Clean-Room Software Deconstruction & Reimagining menggunakan MCP REA
  (Reverse Engineer Anything) dan teknik Code Archaeology untuk membedah aplikasi
  atau sistem pihak ketiga (Web/SaaS, Electron .asar, Windows .NET/C#, APK Android,
  atau Native Binary), mengekstrak cetak biru skema data & logika bisnisnya, lalu
  merancang ulang versi bersih sesuai kebutuhan pengguna. Gunakan skill ini ketika
  pengguna ingin menganalisis cara kerja aplikasi/sistem orang lain untuk diadaptasi
  atau dibangun ulang.
---

# Clean-Room System Deconstructor Skill (`REA` + `Archaeology`)

Skill ini mengatur cara membedah aplikasi atau sistem pihak ketiga secara sistematis menggunakan tool MCP **REA (`rea-deconstructor`)**, menyarikan cetak biru fungsionalnya secara objektif (**Mode Raphael**), lalu membangun ulang versi kustom yang jauh lebih bersih (**Mode Ciel** + `experiment-and-builder` + `system-architect-and-audit`).

---

## 1. Aturan Emas *Clean-Room Reconstruction*

1. **Ekstrak Logika & Spesifikasi, JANGAN Salin Mentah Kode Dekompilasi**:
   * Kode hasil dekompilasi atau *minified bundle* sering kali buruk untuk dirawat, membawa *technical debt* pembuat aslinya, dan terikat hak cipta ekspresi kode.
   * Tujuan bedah sistem adalah menghasilkan **Dokumen Spesifikasi Bersih** (Entitas Data, Rumus Kalkulasi, State Machine, Kontrak API, dan Aturan Validasi), lalu menulis ulang dari nol dengan arsitektur kita sendiri.
2. **Evidence-First (Nol Tebakan)**:
   * Gunakan output *Evidence Bundle* dari MCP `rea` (AST, manifest, metadata `.NET`, endpoint jaringan, atau struktur tabel) sebagai dasar klaim. Nyatakan secara tegas bagian mana yang terverifikasi dari artefak dan bagian mana yang berada di server tertutup pihak ketiga.
3. **Isolasi Keamanan Saat Inspeksi**:
   * Utamakan **inspeksi statis** (membaca `.asar`, `.dll`, `.exe`, `.apk`, konfigurasi, atau skema SQLite lokal) terlebih dahulu sebelum menjalankan aplikasi pihak ketiga yang belum dikenal.

---

## 2. Peta Pemilihan Strategi Bedah Berdasarkan Target

Saat pengguna memberikan folder instalasi aplikasi, file installer/binary, atau URL sistem:

| Jenis Target | Ciri File di Lapangan | Strategi Inspeksi Utama via `REA` & Lokal |
| :--- | :--- | :--- |
| **Desktop Modern (`Electron` / JS)** | Terdapat folder `resources/app.asar` atau `electron.exe` | Gunakan tool REA khusus Electron/JS untuk membongkar `.asar`, memetakan pohon modul AST, membaca kanal IPC (*Main* <-> *Renderer*), dan menemukan skema penyimpanan lokal. |
| **Desktop Bisnis Windows (`.NET` / C#)** | File `.exe` / `.dll` dengan `*.runtimeconfig.json` atau `*.exe.config` | Gunakan inspektor *managed artifact* REA + `ilspycmd` untuk memetakan *namespace*, model entitas, query SQL/ORM, serta rumus perhitungan bisnis di kode C#. |
| **Web App / SaaS (`Web`)** | URL aplikasi web atau bundle frontend statis | Gunakan kapabilitas Web/Network REA (atau kombinasikan dengan subagent `browser` bila butuh interaksi UI) untuk memetakan struktur halaman, payload JSON REST/GraphQL, dan alur *state*. |
| **Mobile Operasional (`.apk` / `.apkm`)** | Paket aplikasi Android | Gunakan inspektor APK REA (+ `JADX` bila terpasang) untuk memetakan `AndroidManifest.xml`, endpoint backend API, model data, dan skema database lokal Room/SQLite. |
| **Native Binary (`C/C++/Rust/Go`)** | `.exe` / `.dll` PE murni tanpa metadata CLR/Electron | Gunakan provider native REA (+ `Ghidra` bila tersedia) untuk mengekstrak string penting, impor fungsi OS/jaringan, dan alur kontrol (*control flow*). |
| **Source Code Legacy / Tanpa Dokumen** | Repo kode tua yang rumit (*Archaeological Dig*) | Jangan baca baris per baris dari atas: petakan dulu `package.json`/dependensi -> skema DB (sumber kebenaran utama) -> *entry points* (routes/CLI) -> telusuri 1 *happy path* utuh dari depan ke belakang. |

---

## 3. Siklus Kerja 4-Tahap (*Survey → Excavate → Critique → Reimagine*)

### Tahap 1: Survei Anatomi Cepat (*Survey*)
* Identifikasi tumpukan teknologi (*tech stack*) aplikasi target, database yang dipakai, ketergantungan layanan luar, dan struktur modul utamanya.

### Tahap 2: Ekskavasi Logika Inti (*Excavate — Mode Raphael*)
Sajikan hasil pembedahan dalam 4 komponen terstruktur:
1. **Model Data & Entitas**: Tabel/objek apa saja yang disimpan dan bagaimana relasinya.
2. **Alur Kerja & Rumus Bisnis**: Urutan proses dari input pengguna hingga hasil akhir (termasuk rumus pajak/diskon/rekonsiliasi/validasi bila ada).
3. **Kontrak Integrasi**: Endpoint API, format file impor/ekspor (Excel/CSV/PDF), atau protokol perangkat keras (printer kasir/scanner/timbangan) bila ada.
4. **Cacat Desain Sistem Asli (*Flaw Audit*)**: Kelemahan keamanan, potensi selisih angka (misal sistem asli memakai `float` untuk uang atau tanpa *audit trail*), dan alur UI yang terlalu berbelit-belit.

### Tahap 3: Kustomisasi Gaya Pengguna (*Tailor — Diskusi bersama Ciel*)
* Tanyakan kepada pengguna bagian mana dari sistem asli yang ingin **dipertahankan**, **dibuang** (karena bikin ribet), atau **ditambahkan** agar pas 100% dengan gaya operasional mereka.

### Tahap 4: Rakit Ulang Bersih (*Clean-Room Rebuild*)
* Setelah cetak biru kustom disetujui (*"Gas"*), serahkan eksekusi pembangunan ke kombinasi skill:
  * `system-architect-and-audit`: Untuk memastikan skema database, keamanan, dan *audit trail* sistem baru jauh lebih kokoh daripada sistem aslinya.
  * `ui-ux-pro-max` + `experiment-and-builder`: Untuk merakit aplikasi baru yang ramping, modern, dan berjalan mulus di Windows.
