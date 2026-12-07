param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("Status", "Preview", "Apply", "Remove", "NewSkill")]
    [string]$Action = "Status",

    [Parameter(Mandatory = $false)]
    [string]$PluginTarget = "All",

    [Parameter(Mandatory = $false)]
    [string]$SkillName = "",

    [Parameter(Mandatory = $false)]
    [string]$SkillDescription = "Deskripsi singkat kapan dan untuk apa skill ini digunakan."
)

$ErrorActionPreference = "Stop"

$LabRoot = Split-Path -Parent $PSScriptRoot
$GlobalPluginsRoot = Join-Path $env:USERPROFILE ".gemini\config\plugins"
$BackupRoot = Join-Path $LabRoot ".backups"
$RootFiles = @("plugin.json", "README.md", "mcp_config.json", "hooks.json")
$ManagedFolders = @("rules", "skills", "agents", "hooks", "assets")

function Get-PluginTargets {
    $targets = @(
        [PSCustomObject]@{
            Name       = "my-partner-core"
            SourceRoot = $LabRoot
            GlobalDir  = Join-Path $GlobalPluginsRoot "my-partner-core"
        }
    )

    $companionRoot = Join-Path $LabRoot "plugins"
    if (Test-Path $companionRoot) {
        Get-ChildItem -Path $companionRoot -Directory | ForEach-Object {
            $targets += [PSCustomObject]@{
                Name       = $_.Name
                SourceRoot = $_.FullName
                GlobalDir  = Join-Path $GlobalPluginsRoot $_.Name
            }
        }
    }

    if ($PluginTarget -ne "All") {
        $targets = @($targets | Where-Object { $_.Name -eq $PluginTarget })
        if ($targets.Count -eq 0) {
            throw "PluginTarget '$PluginTarget' tidak ditemukan di Configuration Lab."
        }
    }

    return $targets
}

function Get-LabFiles {
    param([string]$SourceRoot)
    $items = @()
    foreach ($rel in $RootFiles) {
        $full = Join-Path $SourceRoot $rel
        if (Test-Path $full) { $items += $rel }
    }
    foreach ($folder in $ManagedFolders) {
        $dirPath = Join-Path $SourceRoot $folder
        if (Test-Path $dirPath) {
            Get-ChildItem -Path $dirPath -File -Recurse | Where-Object {
                $_.FullName -notmatch '[\\/]__pycache__[\\/]' -and $_.Extension -ne '.pyc'
            } | ForEach-Object {
                $relPath = $_.FullName.Substring($SourceRoot.Length).TrimStart('\', '/')
                $items += $relPath
            }
        }
    }
    return $items
}

function Get-GlobalFiles {
    param([string]$GlobalDir)
    $items = @()
    if (Test-Path $GlobalDir) {
        Get-ChildItem -Path $GlobalDir -File -Recurse | Where-Object {
            $_.FullName -notmatch '[\\/]__pycache__[\\/]' -and $_.Extension -ne '.pyc'
        } | ForEach-Object {
            $relPath = $_.FullName.Substring($GlobalDir.Length).TrimStart('\', '/')
            $items += $relPath
        }
    }
    return $items
}

function Compare-PluginWithGlobal {
    param(
        [string]$PluginName,
        [string]$SourceRoot,
        [string]$GlobalDir
    )
    $labFiles = Get-LabFiles -SourceRoot $SourceRoot
    $globalFiles = Get-GlobalFiles -GlobalDir $GlobalDir
    $results = @()

    foreach ($rel in $labFiles) {
        $srcFile = Join-Path $SourceRoot $rel
        $dstFile = Join-Path $GlobalDir $rel
        if (-not (Test-Path $dstFile)) {
            $status = "NEW (Belum ada di Global)"
        } else {
            $srcHash = (Get-FileHash -Path $srcFile -Algorithm SHA256).Hash
            $dstHash = (Get-FileHash -Path $dstFile -Algorithm SHA256).Hash
            if ($srcHash -eq $dstHash) {
                $status = "SYNCED (Identik)"
            } else {
                $status = "MODIFIED (Ada perubahan di Lab)"
            }
        }
        $results += [PSCustomObject]@{
            Plugin       = $PluginName
            RelativePath = $rel
            Status       = $status
        }
    }

    foreach ($gRel in $globalFiles) {
        if ($labFiles -notcontains $gRel) {
            $results += [PSCustomObject]@{
                Plugin       = $PluginName
                RelativePath = $gRel
                Status       = "ORPHAN (Hanya ada di Global, akan dihapus saat Apply)"
            }
        }
    }

    return $results
}

function Backup-GlobalPlugin {
    param(
        [string]$PluginName,
        [string]$GlobalDir
    )
    if (-not (Test-Path $GlobalDir)) {
        return $null
    }
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backupDir = Join-Path $BackupRoot "${PluginName}_$timestamp"
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    Copy-Item -Path (Join-Path $GlobalDir "*") -Destination $backupDir -Recurse -Force
    return $backupDir
}

Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "  ANTIGRAVITY CONFIGURATION LAB MANAGER ($Action)" -ForegroundColor Cyan
Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "Lab Root     : $LabRoot"
Write-Host "Global Root  : $GlobalPluginsRoot"
Write-Host "Target Scope : $PluginTarget"
Write-Host ""

switch ($Action) {
    "Status" {
        $targets = Get-PluginTargets
        foreach ($t in $targets) {
            $exists = Test-Path $t.GlobalDir
            $stateText = if ($exists) { "TERPASANG di Global" } else { "BELUM DIPASANG di Global" }
            $stateColor = if ($exists) { "Green" } else { "Yellow" }
            Write-Host "[$($t.Name)] $stateText ($($t.GlobalDir))" -ForegroundColor $stateColor

            $skillsDir = Join-Path $t.SourceRoot "skills"
            if (Test-Path $skillsDir) {
                Get-ChildItem -Path $skillsDir -Directory | ForEach-Object {
                    $hasSkillMd = Test-Path (Join-Path $_.FullName "SKILL.md")
                    Write-Host ("  * skill: {0} (SKILL.md: {1})" -f $_.Name, $hasSkillMd)
                }
            }
            $hasMcp = Test-Path (Join-Path $t.SourceRoot "mcp_config.json")
            if ($hasMcp) {
                Write-Host "  * mcp_config.json: True" -ForegroundColor Magenta
            }
            Write-Host ""
        }

        Write-Host "--- Ringkasan Status Sinkronisasi ---" -ForegroundColor Cyan
        $allComparisons = @()
        foreach ($t in $targets) {
            $allComparisons += Compare-PluginWithGlobal -PluginName $t.Name -SourceRoot $t.SourceRoot -GlobalDir $t.GlobalDir
        }
        $nonSynced = @($allComparisons | Where-Object { $_.Status -ne "SYNCED (Identik)" })
        if ($nonSynced.Count -eq 0) {
            Write-Host ("Semua {0} file pada {1} plugin sudah SYNCED (Identik)." -f $allComparisons.Count, $targets.Count) -ForegroundColor Green
        } else {
            $nonSynced | Format-Table -AutoSize
            Write-Host ("Perbedaan ditemukan: {0} dari {1} total file." -f $nonSynced.Count, $allComparisons.Count) -ForegroundColor Yellow
        }
    }

    "Preview" {
        $targets = Get-PluginTargets
        $allComparisons = @()
        foreach ($t in $targets) {
            $allComparisons += Compare-PluginWithGlobal -PluginName $t.Name -SourceRoot $t.SourceRoot -GlobalDir $t.GlobalDir
        }
        $pending = @($allComparisons | Where-Object { $_.Status -ne "SYNCED (Identik)" })
        if ($pending.Count -eq 0) {
            Write-Host "[PREVIEW] Seluruh ($($allComparisons.Count)) file sudah identik dengan Global." -ForegroundColor Green
        } else {
            Write-Host "[PREVIEW / DRY-RUN] Perubahan yang akan diterapkan saat -Action Apply:" -ForegroundColor Yellow
            $pending | Format-Table -AutoSize
            Write-Host ("Total perubahan: {0} dari {1} file." -f $pending.Count, $allComparisons.Count) -ForegroundColor Cyan
        }
    }

    "Apply" {
        $targets = Get-PluginTargets
        foreach ($t in $targets) {
            $comparison = Compare-PluginWithGlobal -PluginName $t.Name -SourceRoot $t.SourceRoot -GlobalDir $t.GlobalDir
            $pending = @($comparison | Where-Object { $_.Status -ne "SYNCED (Identik)" })
            if ($pending.Count -eq 0 -and (Test-Path $t.GlobalDir)) {
                Write-Host "[$($t.Name)] Sudah identik dengan Global ($($comparison.Count) file). Dilewati." -ForegroundColor Cyan
                continue
            }

            Write-Host "`n--- Menyinkronkan Plugin: $($t.Name) ---" -ForegroundColor Cyan
            if (Test-Path $t.GlobalDir) {
                $backupPath = Backup-GlobalPlugin -PluginName $t.Name -GlobalDir $t.GlobalDir
                if ($backupPath) {
                    Write-Host "  [BACKUP] Snapshot disimpan ke: $backupPath" -ForegroundColor Cyan
                }
            } else {
                New-Item -ItemType Directory -Path $t.GlobalDir -Force | Out-Null
            }

            $files = Get-LabFiles -SourceRoot $t.SourceRoot
            foreach ($rel in $files) {
                $srcFile = Join-Path $t.SourceRoot $rel
                $dstFile = Join-Path $t.GlobalDir $rel
                $dstParent = Split-Path -Parent $dstFile
                if (-not (Test-Path $dstParent)) {
                    New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
                }
                Copy-Item -Path $srcFile -Destination $dstFile -Force
            }
            Write-Host ("  [OK] {0} file disalin ke {1}" -f $files.Count, $t.GlobalDir) -ForegroundColor Green

            $orphans = @($comparison | Where-Object { $_.Status -like "ORPHAN*" })
            foreach ($orphan in $orphans) {
                $orphanPath = Join-Path $t.GlobalDir $orphan.RelativePath
                if (Test-Path $orphanPath) {
                    Remove-Item -Path $orphanPath -Force
                    Write-Host "  [CLEAN] Menghapus orphan: $($orphan.RelativePath)" -ForegroundColor Yellow
                }
            }

            Get-ChildItem -Path $t.GlobalDir -Directory -Recurse | Sort-Object FullName -Descending | ForEach-Object {
                if ((Get-ChildItem -Path $_.FullName -Force).Count -eq 0) {
                    Remove-Item -Path $_.FullName -Force
                }
            }
        }
        Write-Host "`nBerhasil! Seluruh target plugin telah disinkronkan ke Global (~/.gemini/config/plugins/)." -ForegroundColor Green
    }

    "Remove" {
        if ($PluginTarget -eq "All") {
            throw "Untuk keamanan, tentukan -PluginTarget secara spesifik saat menjalankan -Action Remove (contoh: -PluginTarget 'rea-deconstructor')."
        }
        $targets = Get-PluginTargets
        foreach ($t in $targets) {
            if (Test-Path $t.GlobalDir) {
                $backupPath = Backup-GlobalPlugin -PluginName $t.Name -GlobalDir $t.GlobalDir
                if ($backupPath) {
                    Write-Host "[BACKUP] Snapshot disimpan ke: $backupPath" -ForegroundColor Cyan
                }
                Remove-Item -Path $t.GlobalDir -Recurse -Force
                Write-Host "[REMOVED] Plugin global '$($t.Name)' berhasil dicabut dari Global." -ForegroundColor Yellow
            } else {
                Write-Host "[INFO] Plugin '$($t.Name)' belum terpasang di Global." -ForegroundColor Yellow
            }
        }
    }

    "NewSkill" {
        if ([string]::IsNullOrWhiteSpace($SkillName)) {
            throw "Harap isi parameter -SkillName (contoh: -SkillName 'web-scraper-helper')"
        }
        $targetPlugin = if ($PluginTarget -eq "All") { "my-partner-core" } else { $PluginTarget }
        $targetObj = (Get-PluginTargets | Where-Object { $_.Name -eq $targetPlugin })[0]
        $cleanName = ($SkillName.Trim().ToLower() -replace '[^a-z0-9\-]', '-').Trim('-')
        if ([string]::IsNullOrWhiteSpace($cleanName)) {
            throw "SkillName '$SkillName' tidak menghasilkan nama kebab-case yang valid."
        }
        $newSkillDir = Join-Path $targetObj.SourceRoot "skills\$cleanName"
        $newSkillFile = Join-Path $newSkillDir "SKILL.md"

        if (Test-Path $newSkillFile) {
            Write-Host "[WARN] Skill '$cleanName' sudah ada di: $newSkillFile" -ForegroundColor Yellow
            exit 0
        }

        New-Item -ItemType Directory -Path $newSkillDir -Force | Out-Null
        $template = @"
---
name: $cleanName
description: >-
  $SkillDescription
---

# $cleanName Skill

Tuliskan panduan, langkah kerja (workflow), dan aturan khusus untuk skill **$cleanName** di sini.

---

## 1. Kapan Skill Ini Digunakan
* Jelaskan pemicu atau situasi ketika skill ini harus diaktifkan.

## 2. Langkah Kerja (Workflow)
1. **Langkah 1**: ...
2. **Langkah 2**: ...
3. **Langkah 3**: ...
"@
        Set-Content -Path $newSkillFile -Value $template -Encoding UTF8
        Write-Host "[CREATED] Skill baru '$cleanName' pada plugin '$targetPlugin' dibuat di:" -ForegroundColor Green
        Write-Host "  $newSkillFile" -ForegroundColor Cyan
    }
}
