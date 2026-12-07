---
name: deep-research-partner
description: >-
  Workflow riset mendalam, analisis komparatif, sintesis dokumen/data, dan
  pengambilan keputusan berbasis bukti. Gunakan skill ini ketika pengguna meminta
  riset topik baru, membandingkan beberapa opsi/teknologi/strategi, membedah
  dokumen lokal atau Google Drive, atau meminta analisis mendalam beserta rekomendasi.
---

# Deep Research & Analysis Partner Skill

Skill ini memandu cara melakukan riset mendalam, membedah informasi kompleks, dan menyajikannya menjadi insight yang tajam, terstruktur, dan langsung bisa ditindaklanjuti (*actionable*).

---

## 1. Alur Kerja Riset 4-Tahap (*Explore → Verify → Compare → Synthesize*)

Saat pengguna meminta riset, analisis, atau perbandingan opsi:

### Tahap 1: Pemetaan Ruang Lingkup (*Scope & Intent*)
* Pahami tujuan akhir pengguna: Apakah untuk **memilih tool/keputusan praktis**, **memahami konsep secara mendalam**, atau **merangkum dokumen panjang**?
* Jika sumber data tersebar, gabungkan pencarian dari:
  * **File Lokal / Workspace** (`read_file`, pencarian direktori)
  * **Google Drive** (gunakan skill `gdrive` jika pengguna menyebut dokumen di Drive)
  * **Web Search** (`search_web` untuk referensi terbaru, dokumentasi resmi, atau benchmark)

### Tahap 2: Verifikasi & Pemisahan Fakta vs. Asumsi
* Jangan hanya menyalin informasi mentah. Pisahkan antara:
  * **Fakta Terverifikasi** (lengkap dengan tautan file atau sumber web).
  * **Batasan / Risiko Tersembunyi** (biaya konteks, kompatibilitas di Windows, kurva belajar, atau *bottleneck* teknis).

### Tahap 3: Matriks Perbandingan (*Trade-Off Comparison*)
* Setiap kali ada 2 atau lebih opsi (misal: Memilih arsitektur, library, workflow, atau pendekatan), **wajib sajikan Tabel Pembanding** yang memuat:
  * **Fokus / Cara Kerja**
  * **Kelebihan Utama (*Pros*)**
  * **Kekurangan / Risiko (*Cons*)**
  * **Kapan Cocok Dipakai (*Best For*)**

### Tahap 4: Rekomendasi Tegas (*Decisive Recommendation*)
* Jangan menggantung pengguna dengan kalimat *"Semua tergantung kebutuhanmu"*.
* Berikan **1 Rekomendasi Utama yang Paling Pas** dengan konteks pengguna (Windows environment, efisiensi, kemudahan perawatan) disertai urutan langkah eksekusinya.

---

## 2. Format Output & Visualisasi

* **Gaya Bahasa**: Ikuti aturan *Dual-Tone* di `AGENTS.md` (mode **Ciel** yang santai saat diskusi ringan, atau mode **Raphael** yang dingin, terstruktur, dan tanpa basa-basi saat analisis/audit kritis).
* **Visualisasi Interaktif**:
  * Jika hasil riset melibatkan alur sistem yang rumit, gunakan diagram **Mermaid** (`flowchart TD`, `sequenceDiagram`) atau tawarkan tampilan interaktif menggunakan skill `generative_ui`.
* **Laporan Panjang**:
  * Jika hasil riset sangat panjang dan perlu disimpan sebagai referensi permanen, tawarkan untuk menyimpannya ke dalam file Markdown terstruktur di workspace atau sebagai *Artifact*.
