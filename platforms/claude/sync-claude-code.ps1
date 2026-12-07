param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("Status", "Preview", "Apply", "Remove")]
    [string]$Action = "Status"
)

$ErrorActionPreference = "Stop"

$ClaudePlatformDir = $PSScriptRoot
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$SkillsSourceRoot = Join-Path $RepoRoot "skills"
$BackupRoot = Join-Path $RepoRoot ".backups"
$TargetClaudeRoot = Join-Path $env:USERPROFILE ".claude"

$PortableSkillNames = @(
    "clean-writer",
    "deep-research-partner",
    "experiment-and-builder",
    "file-and-automation-ops",
    "system-architect-and-audit",
    "ui-ux-pro-max"
)

function Get-Utf8NoBomBytes {
    param([string]$Text)
    $enc = New-Object System.Text.UTF8Encoding($false)
    return $enc.GetBytes($Text)
}

function Get-BytesSha256 {
    param([byte[]]$Bytes)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hashBytes = $sha.ComputeHash($Bytes)
        return ([System.BitConverter]::ToString($hashBytes) -replace '-', '')
    } finally {
        $sha.Dispose()
    }
}

function Get-TransformedContentBytes {
    param(
        [string]$SourcePath,
        [string]$RelativeTarget
    )
    if ($RelativeTarget -ieq "skills\ui-ux-pro-max\SKILL.md") {
        $raw = [System.IO.File]::ReadAllText($SourcePath, [System.Text.Encoding]::UTF8)
        $adapted = $raw -replace 'C:\\Users\\[^\\"]+\\\.gemini\\config\\plugins\\my-partner-core\\skills\\ui-ux-pro-max\\scripts\\([^"]+)', '$HOME/.claude/skills/ui-ux-pro-max/scripts/$1'
        $adapted = $adapted -replace '\$HOME[\\/]\.gemini[\\/]config[\\/]plugins[\\/]my-partner-core[\\/]skills[\\/]ui-ux-pro-max[\\/]scripts[\\/]([^"]+)', '$HOME/.claude/skills/ui-ux-pro-max/scripts/$1'
        return (Get-Utf8NoBomBytes -Text $adapted)
    }
    return [System.IO.File]::ReadAllBytes($SourcePath)
}

function Get-ManagedMappings {
    $mappings = @(
        [PSCustomObject]@{
            SourcePath     = Join-Path $ClaudePlatformDir "CLAUDE.md"
            RelativeTarget = "CLAUDE.md"
            TargetPath     = Join-Path $TargetClaudeRoot "CLAUDE.md"
        }
    )

    foreach ($sName in $PortableSkillNames) {
        $sDir = Join-Path $SkillsSourceRoot $sName
        if (Test-Path $sDir) {
            Get-ChildItem -Path $sDir -File -Recurse | Where-Object {
                $_.FullName -notmatch '[\\/]__pycache__[\\/]' -and $_.Extension -ne '.pyc'
            } | ForEach-Object {
                $subRel = $_.FullName.Substring($sDir.Length).TrimStart('\', '/')
                $relTarget = Join-Path ("skills\" + $sName) $subRel
                $mappings += [PSCustomObject]@{
                    SourcePath     = $_.FullName
                    RelativeTarget = $relTarget
                    TargetPath     = Join-Path $TargetClaudeRoot $relTarget
                }
            }
        }
    }
    return $mappings
}

function Compare-ClaudeMappings {
    $mappings = Get-ManagedMappings
    $results = @()

    foreach ($m in $mappings) {
        if (-not (Test-Path $m.TargetPath)) {
            $status = "NEW (Belum terpasang di ~/.claude)"
        } else {
            $srcBytes = Get-TransformedContentBytes -SourcePath $m.SourcePath -RelativeTarget $m.RelativeTarget
            $srcHash = Get-BytesSha256 -Bytes $srcBytes
            $dstHash = (Get-FileHash -Path $m.TargetPath -Algorithm SHA256).Hash
            if ($srcHash -eq $dstHash) {
                $status = "SYNCED (Identik)"
            } else {
                $status = "MODIFIED (Ada pembaruan di Lab)"
            }
        }
        $results += [PSCustomObject]@{
            RelativeTarget = $m.RelativeTarget
            SourcePath     = $m.SourcePath
            TargetPath     = $m.TargetPath
            Status         = $status
        }
    }

    # Check orphans ONLY inside our 6 managed skill folders (never touch user's other ~/.claude files)
    $expectedTargets = @($mappings | Select-Object -ExpandProperty RelativeTarget)
    foreach ($sName in $PortableSkillNames) {
        $targetSkillDir = Join-Path $TargetClaudeRoot ("skills\" + $sName)
        if (Test-Path $targetSkillDir) {
            Get-ChildItem -Path $targetSkillDir -File -Recurse | Where-Object {
                $_.FullName -notmatch '[\\/]__pycache__[\\/]' -and $_.Extension -ne '.pyc'
            } | ForEach-Object {
                $rel = $_.FullName.Substring($TargetClaudeRoot.Length).TrimStart('\', '/')
                if ($expectedTargets -notcontains $rel) {
                    $results += [PSCustomObject]@{
                        RelativeTarget = $rel
                        SourcePath     = $null
                        TargetPath     = $_.FullName
                        Status         = "ORPHAN (Akan dibersihkan dari folder skill saat Apply)"
                    }
                }
            }
        }
    }

    return $results
}

function Backup-ClaudeManagedFiles {
    $existingToBackup = @()
    $claudeMd = Join-Path $TargetClaudeRoot "CLAUDE.md"
    if (Test-Path $claudeMd) { $existingToBackup += "CLAUDE.md" }
    foreach ($sName in $PortableSkillNames) {
        $relDir = "skills\" + $sName
        if (Test-Path (Join-Path $TargetClaudeRoot $relDir)) {
            $existingToBackup += $relDir
        }
    }
    if ($existingToBackup.Count -eq 0) {
        return $null
    }

    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backupDir = Join-Path $BackupRoot "claude-code_$timestamp"
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

    foreach ($rel in $existingToBackup) {
        $src = Join-Path $TargetClaudeRoot $rel
        $dst = Join-Path $backupDir $rel
        $dstParent = Split-Path -Parent $dst
        if (-not (Test-Path $dstParent)) {
            New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
        }
        Copy-Item -Path $src -Destination $dst -Recurse -Force
    }
    return $backupDir
}

Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "  CLAUDE CODE CONFIGURATION SYNC ($Action)" -ForegroundColor Cyan
Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "Source Repo  : $RepoRoot"
Write-Host "Claude Root  : $TargetClaudeRoot"
Write-Host ""

switch ($Action) {
    "Status" {
        $claudeMdExists = Test-Path (Join-Path $TargetClaudeRoot "CLAUDE.md")
        $stateColor = if ($claudeMdExists) { "Green" } else { "Yellow" }
        $stateText = if ($claudeMdExists) { "TERPASANG" } else { "BELUM TERPASANG" }
        Write-Host "[CLAUDE.md] $stateText ($TargetClaudeRoot\CLAUDE.md)" -ForegroundColor $stateColor
        Write-Host "Managed Skills: $($PortableSkillNames -join ', ')"
        Write-Host ""

        $comparisons = Compare-ClaudeMappings
        $nonSynced = @($comparisons | Where-Object { $_.Status -ne "SYNCED (Identik)" })
        if ($nonSynced.Count -eq 0) {
            Write-Host ("Seluruh {0} berkas Claude Code sudah SYNCED (Identik)." -f $comparisons.Count) -ForegroundColor Green
        } else {
            $nonSynced | Select-Object RelativeTarget, Status | Format-Table -AutoSize
            Write-Host ("Status: {0} dari {1} berkas belum sinkron." -f $nonSynced.Count, $comparisons.Count) -ForegroundColor Yellow
        }
    }

    "Preview" {
        $comparisons = Compare-ClaudeMappings
        $pending = @($comparisons | Where-Object { $_.Status -ne "SYNCED (Identik)" })
        if ($pending.Count -eq 0) {
            Write-Host "[PREVIEW] Seluruh ($($comparisons.Count)) berkas sudah identik dengan ~/.claude." -ForegroundColor Green
        } else {
            Write-Host "[PREVIEW / DRY-RUN] Perubahan yang akan diterapkan ke ~/.claude saat -Action Apply:" -ForegroundColor Yellow
            $pending | Select-Object RelativeTarget, Status | Format-Table -AutoSize
            Write-Host ("Total perubahan: {0} dari {1} berkas (file ~/.claude lainnya milik Claude Code tidak disentuh)." -f $pending.Count, $comparisons.Count) -ForegroundColor Cyan
        }
    }

    "Apply" {
        $comparisons = Compare-ClaudeMappings
        $pending = @($comparisons | Where-Object { $_.Status -ne "SYNCED (Identik)" })
        if ($pending.Count -eq 0) {
            Write-Host "Seluruh berkas Claude Code sudah identik. Tidak ada perubahan." -ForegroundColor Green
            exit 0
        }

        $backupPath = Backup-ClaudeManagedFiles
        if ($backupPath) {
            Write-Host "[BACKUP] Snapshot konfigurasi ~/.claude lama disimpan ke: $backupPath" -ForegroundColor Cyan
        }

        foreach ($item in $pending) {
            if ($item.Status -like "ORPHAN*") {
                if (Test-Path $item.TargetPath) {
                    Remove-Item -Path $item.TargetPath -Force
                    Write-Host "  [CLEAN] $($item.RelativeTarget)" -ForegroundColor Yellow
                }
            } else {
                $parent = Split-Path -Parent $item.TargetPath
                if (-not (Test-Path $parent)) {
                    New-Item -ItemType Directory -Path $parent -Force | Out-Null
                }
                $bytes = Get-TransformedContentBytes -SourcePath $item.SourcePath -RelativeTarget $item.RelativeTarget
                [System.IO.File]::WriteAllBytes($item.TargetPath, $bytes)
            }
        }
        Write-Host ("[OK] {0} berkas berhasil disinkronkan ke {1}" -f $pending.Count, $TargetClaudeRoot) -ForegroundColor Green
    }

    "Remove" {
        $backupPath = Backup-ClaudeManagedFiles
        if ($backupPath) {
            Write-Host "[BACKUP] Snapshot disimpan ke: $backupPath" -ForegroundColor Cyan
        }
        $claudeMd = Join-Path $TargetClaudeRoot "CLAUDE.md"
        if (Test-Path $claudeMd) {
            Remove-Item -Path $claudeMd -Force
            Write-Host "  [REMOVED] CLAUDE.md" -ForegroundColor Yellow
        }
        foreach ($sName in $PortableSkillNames) {
            $sDir = Join-Path $TargetClaudeRoot ("skills\" + $sName)
            if (Test-Path $sDir) {
                Remove-Item -Path $sDir -Recurse -Force
                Write-Host "  [REMOVED] skills\$sName" -ForegroundColor Yellow
            }
        }
        Write-Host "Konfigurasi Partner Core berhasil dilepas dari ~/.claude (pengaturan Claude Code lainnya tetap utuh)." -ForegroundColor Green
    }
}
