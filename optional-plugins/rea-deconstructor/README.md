# Optional Add-On: REA System Deconstructor (`rea-deconstructor`)

Plugin modular pendamping untuk pengguna yang membutuhkan kapabilitas **Reverse Engineering & Clean-Room Software Deconstruction** (Web/SaaS, Electron `.asar`, `.NET`/C#, Android `.apk`, hingga Binary Native).

Plugin ini diletakkan di folder `optional-plugins/` agar pengguna baru yang belum memasang `rea-agents` tidak mengalami error MCP saat pertama kali menyinkronkan konfigurasi utama.

## Cara Mengaktifkan

1. Pasang paket CLI `rea-agents` secara global (membutuhkan Node.js modern, disarankan Node 22/24+, serta tool opsional seperti `ilspycmd`, `JADX`, atau `Ghidra` sesuai target analisis):
   ````powershell
   npm install -g rea-agents
   ````
2. Salin `mcp_config.example.json` menjadi `mcp_config.json` di dalam folder ini (sesuaikan path executable `node` / `rea-agents` apabila instalasi Node.js berada di path kustom).
3. Pindahkan folder `rea-deconstructor` dari `optional-plugins/` ke `plugins/` (buat folder `plugins/` di root repo jika belum ada):
   ````powershell
   New-Item -ItemType Directory -Path ".\plugins" -Force | Out-Null
   Copy-Item -Path ".\optional-plugins\rea-deconstructor" -Destination ".\plugins\rea-deconstructor" -Recurse -Force
   powershell -ExecutionPolicy Bypass -File ".\scripts\sync-config.ps1" -Action Apply
   ````
4. Tips hemat sumber daya: matikan toggle plugin `rea-deconstructor` di menu **Customizations** Antigravity saat sedang mengerjakan repository kode biasa, dan nyalakan hanya ketika hendak membedah artefak aplikasi.