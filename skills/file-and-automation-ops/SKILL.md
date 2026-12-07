---
name: file-and-automation-ops
description: >-
  Workflow manajemen file lokal Windows & Google Drive, perapian struktur folder,
  batch rename, pengarsipan, serta pembuatan script automasi tugas harian.
  Gunakan skill ini saat pengguna meminta merapikan folder, mengelola file masal,
  mengautomasi pekerjaan berulang, atau menyinkronkan file.
---

# File Management & Automation Ops Skill

Skill ini mengatur cara membantu pengguna mengelola file, merapikan struktur direktori (baik di PC lokal Windows maupun Google Drive), serta merakit script automasi yang aman dan bebas risiko kehilangan data.

---

## 1. Prinsip Emas: *Audit → Dry-Run Preview → Eksekusi*

Jangan pernah langsung memindahkan, mengganti nama (*rename*), atau menghapus banyak file sekaligus tanpa melewati 3 langkah ini:

### Langkah 1: Audit & Pemetaan Kondisi Saat Ini (*Read-Only*)
* Gunakan perintah PowerShell (`Get-ChildItem`, `Measure-Object`, pengelompokan ekstensi/tanggal) untuk memetakan isi folder yang ingin dirapikan.
* Laporkan ringkasan singkat ke pengguna: jumlah file, ukuran total, jenis ekstensi yang ada, dan file duplikat/berantakan yang ditemukan.

### Langkah 2: Usulan Struktur & Simulasi (*Dry-Run / Preview*)
* Tampilkan **Rencana Perubahan (*Before → After*)** dalam bentuk tabel atau pohon direktori (*directory tree*).
* Jika menggunakan script PowerShell atau Python untuk operasi masal, pastikan script mendukung mode `-WhatIf` atau `--dry-run` sehingga pengguna bisa meninjau daftar file yang akan terdampak.
* **Tunggu persetujuan pengguna** (*"Gas"*, *"Sikat"*, *"Lanjut"*) sebelum menjalankan mode eksekusi nyata.

### Langkah 3: Eksekusi Aman & Log Perubahan
* Saat mengeksekusi pemindahan atau *batch rename*:
  * Hindari menimpa (*overwrite*) file yang namanya bentrok—tambahkan penanda unik atau tanyakan dulu.
  * Untuk operasi besar, buat log sederhana (atau kemampuan *undo/rollback*) agar perubahan mudah dilacak.

---

## 2. Panduan Pembuatan Script Automasi (Windows-First)

Saat pengguna meminta dibuatkan automasi untuk tugas berulang:
1. **Pilih Mesin Eksekusi Terbaik**:
   * **PowerShell (`*.ps1`)**: Untuk automasi file Windows, *scheduled task*, manajemen proses/aplikasi lokal, backup folder, dan shortcut.
   * **Python (`*.py`)**: Untuk pemrosesan isi file (Excel/CSV, PDF, JSON, Markdown), integrasi API, atau logika pembersihan data kompleks.
   * **Built-in Automation Skill**: Jika pengguna ingin tugas berjalan terjadwal secara berkala di latar belakang Antigravity, kombinasikan dengan skill `automation` (atau perintah `/schedule`).
2. **Desain Script yang Ramah Pengguna**:
   * Selalu beri parameter yang jelas (misal `-TargetDir`, `-DryRun`, `-Backup`).
   * Tampilkan output berwarna/rapi di terminal agar mudah dibaca.
   * Sertakan komentar singkat di dalam script supaya mudah dimodifikasi di kemudian hari.
