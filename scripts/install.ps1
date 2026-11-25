[CmdletBinding()]
param(
    [string]$ClaudeHome = (Join-Path $HOME '.claude'),
    [switch]$DryRun,
    [switch]$Force,
    [switch]$List
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot

if ($List) {
    Get-Content -LiteralPath (Join-Path $repoRoot 'sources/manifest.json') -Raw -Encoding UTF8 |
        ConvertFrom-Json |
        Format-Table id, category, installed_locally, @{Label = 'install.command'; Expression = { $_.install.command }} -AutoSize -Wrap
    return
}

function Find-Entry([string]$Path) {
    # Enumerate the parent so dangling junctions still count as occupied names.
    $parent = Split-Path -LiteralPath $Path
    if ([IO.Directory]::Exists($parent)) {
        $name = Split-Path -Path $Path -Leaf
        Get-ChildItem -LiteralPath $parent -Force | Where-Object Name -EQ $name
    }
}

function Test-SameJunction($Entry, [string]$Target) {
    if ($Entry.LinkType -ne 'Junction') {
        return $false
    }

    $linkTarget = [string]($Entry.Target | Select-Object -First 1)
    if (-not $linkTarget) {
        return $false
    }
    if ($linkTarget.StartsWith('\??\') -or $linkTarget.StartsWith('\\?\')) {
        $linkTarget = $linkTarget.Substring(4)
        if ($linkTarget.StartsWith('UNC\', [StringComparison]::OrdinalIgnoreCase)) {
            $linkTarget = '\\' + $linkTarget.Substring(4)
        }
    }

    $normalized = [IO.Path]::GetFullPath($linkTarget).TrimEnd('\', '/')
    return [string]::Equals($normalized, $Target.TrimEnd('\', '/'), [StringComparison]::OrdinalIgnoreCase)
}

function Move-ToBackup($Entry) {
    $stamp = Get-Date
    do {
        $backupPath = '{0}.bak-{1}' -f $Entry.FullName, $stamp.ToString('yyyyMMddHHmmss')
        $stamp = $stamp.AddSeconds(1)
    } while (Find-Entry $backupPath)

    if ($DryRun) {
        Write-Host "[DryRun] 备份 $($Entry.FullName) → $backupPath"
    } else {
        Move-Entry $Entry $backupPath
        Write-Host "已备份 $($Entry.FullName) → $backupPath"
    }
    return $backupPath
}

function Move-Entry($Entry, [string]$Destination) {
    # Moving a directory entry preserves the junction itself.
    if ($Entry.PSIsContainer) {
        [IO.Directory]::Move($Entry.FullName, $Destination)
    } else {
        [IO.File]::Move($Entry.FullName, $Destination)
    }
}

function Restore-Backup([string]$BackupPath, [string]$Destination) {
    if ($BackupPath -and -not (Find-Entry $Destination)) {
        Move-Entry (Find-Entry $BackupPath) $Destination
        Write-Host "已恢复 $Destination"
    }
}

$sourceSkills = Join-Path $repoRoot 'skills'
$sourceAesthetic = Join-Path $repoRoot 'AESTHETIC.md'
$sourceHash = (Get-FileHash -LiteralPath $sourceAesthetic -Algorithm SHA256).Hash
$skills = @(Get-ChildItem -LiteralPath $sourceSkills -Directory -Force |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf })

$claudeRoot = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ClaudeHome)
$skillsHome = Join-Path $claudeRoot 'skills'
$designHome = Join-Path $claudeRoot 'design'
$destinationAesthetic = Join-Path $designHome 'AESTHETIC.md'
$linked = 0
$skipped = 0
$backups = @()

foreach ($folder in @($skillsHome, $designHome)) {
    if (-not [IO.Directory]::Exists($folder)) {
        if ($DryRun) {
            Write-Host "[DryRun] 创建目录 $folder"
        } else {
            [void][IO.Directory]::CreateDirectory($folder)
        }
    }
}

foreach ($skill in $skills) {
    $target = $skill.FullName
    $destination = Join-Path $skillsHome $skill.Name
    $existing = Find-Entry $destination
    $backup = $null
    if ($existing) {
        if (Test-SameJunction $existing $target) {
            Write-Host "已链接 $destination"
            $skipped++
            continue
        }
        if (-not $Force) {
            Write-Warning "同名目标已存在，已跳过 $destination"
            $skipped++
            continue
        }
        $backup = Move-ToBackup $existing
        $backups += $backup
    }

    if ($DryRun) {
        Write-Host "[DryRun] 创建目录联接 $destination → $target"
    } else {
        try {
            New-Item -ItemType Junction -Path $destination -Target $target | Out-Null
        } catch {
            Restore-Backup $backup $destination
            throw
        }
        Write-Host "已创建目录联接 $destination → $target"
    }
    $linked++
}

$aesthetic = Find-Entry $destinationAesthetic
if ($aesthetic -and -not $aesthetic.PSIsContainer -and [IO.File]::Exists($destinationAesthetic) -and
    (Get-FileHash -LiteralPath $destinationAesthetic -Algorithm SHA256).Hash -eq $sourceHash) {
    Write-Host "AESTHETIC.md 内容相同，已跳过 $destinationAesthetic"
    $skipped++
} else {
    $backup = $null
    if ($aesthetic) {
        $backup = Move-ToBackup $aesthetic
        $backups += $backup
    }
    if ($DryRun) {
        Write-Host "[DryRun] 复制 $sourceAesthetic → $destinationAesthetic"
    } else {
        try {
            [IO.File]::Copy($sourceAesthetic, $destinationAesthetic)
        } catch {
            Restore-Backup $backup $destinationAesthetic
            throw
        }
        Write-Host "已复制 $destinationAesthetic"
    }
}

$summary = if ($DryRun) { '[DryRun] 预计' } else { '汇总' }
$backupSummary = if ($backups.Count) { $backups -join '、' } else { '无' }
Write-Host "$summary 链接 $linked 个，跳过 $skipped 个，备份 $backupSummary"
