$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$sandbox = Join-Path $PSScriptRoot "test-install-$([guid]::NewGuid().ToString('N'))"
$failure = $null
$createdSandbox = $false

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) {
        throw $Message
    }
}

function Invoke-Installer {
    param([string]$ClaudeHome, [switch]$DryRun, [switch]$Force, [switch]$List)

    & $installer @PSBoundParameters 3>&1 6>&1 | Out-String -Width 300
}

function Assert-Junction([string]$Path, [string]$Target) {
    $item = Get-Item -LiteralPath $Path -Force
    Assert-True ($item.LinkType -eq 'Junction') "Expected a junction at $Path"
    Assert-True (([string]($item.Target | Select-Object -First 1)).TrimEnd('\') -eq $Target) "Wrong junction target at $Path"
    Assert-True ([IO.File]::Exists((Join-Path $Path 'SKILL.md'))) "Cannot read SKILL.md through $Path"
}

function Get-Backups([string]$Directory, [string]$Name) {
    Get-ChildItem -LiteralPath $Directory -Force |
        Where-Object { $_.Name -match ('^{0}\.bak-\d{{14}}$' -f [regex]::Escape($Name)) }
}

function Remove-TestLinks([string]$Directory) {
    foreach ($item in Get-ChildItem -LiteralPath $Directory -Force) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            if ($item.PSIsContainer) {
                [IO.Directory]::Delete($item.FullName, $false)
            } else {
                [IO.File]::Delete($item.FullName)
            }
        } elseif ($item.PSIsContainer) {
            Remove-TestLinks $item.FullName
        }
    }
}

try {
    New-Item -ItemType Directory -Path $sandbox | Out-Null
    $createdSandbox = $true
    $fixture = Join-Path $sandbox '仓库 副本'
    $claudeHome = Join-Path $sandbox 'Claude 测试'
    $conflictHome = Join-Path $sandbox 'Claude 冲突'
    $skillName = '设计 技能'
    $skill = Join-Path $fixture "skills/$skillName"
    $fixtureScripts = Join-Path $fixture 'scripts'
    $fixtureSources = Join-Path $fixture 'sources'
    foreach ($directory in @($skill, $fixtureScripts, $fixtureSources, (Join-Path $fixture 'skills/无技能文件'))) {
        [void][IO.Directory]::CreateDirectory($directory)
    }
    $installer = Join-Path $fixtureScripts 'install.ps1'
    $manifestPath = Join-Path $fixtureSources 'manifest.json'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'install.ps1') -Destination $installer
    Copy-Item -LiteralPath (Join-Path $repoRoot 'sources/manifest.json') -Destination $manifestPath
    [IO.File]::WriteAllText((Join-Path $skill 'SKILL.md'), 'test skill')
    [IO.File]::WriteAllText((Join-Path $fixture 'AESTHETIC.md'), 'repository aesthetic')

    $link = Join-Path $claudeHome "skills/$skillName"
    $design = Join-Path $claudeHome 'design'
    $aesthetic = Join-Path $design 'AESTHETIC.md'

    $dryRunLog = Invoke-Installer -ClaudeHome $claudeHome -DryRun
    Assert-True ($dryRunLog -match '创建目录联接' -and $dryRunLog -match '复制') 'Dry run should print the install actions'
    Assert-True (-not [IO.Directory]::Exists($claudeHome)) 'Dry run created ClaudeHome'

    $firstLog = Invoke-Installer -ClaudeHome $claudeHome
    Assert-Junction $link $skill
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $claudeHome 'skills/无技能文件'))) 'A directory without SKILL.md was installed'
    Assert-True ((Get-Content -LiteralPath $aesthetic -Raw) -eq 'repository aesthetic') 'First install did not copy AESTHETIC.md'
    Assert-True (-not (Get-Item -LiteralPath $aesthetic).LinkType) 'AESTHETIC.md should be a copy'
    Assert-True ($firstLog -match '链接 1 个，跳过 0 个') 'Wrong first-install summary'

    $aestheticTime = [DateTime]::UtcNow.AddDays(-1)
    [IO.File]::SetLastWriteTimeUtc($aesthetic, $aestheticTime)
    $aestheticTime = [IO.File]::GetLastWriteTimeUtc($aesthetic)
    $repeatLog = Invoke-Installer -ClaudeHome $claudeHome -Force
    Assert-Junction $link $skill
    Assert-True ($repeatLog -match '已链接' -and $repeatLog -match '内容相同' -and $repeatLog -match '链接 0 个，跳过 2 个，备份 无') 'Repeat install should skip both destinations'
    Assert-True ([IO.File]::GetLastWriteTimeUtc($aesthetic) -eq $aestheticTime) 'Equal AESTHETIC.md was rewritten'
    Assert-True (@(Get-Backups $design 'AESTHETIC.md').Count -eq 0) 'Equal AESTHETIC.md was backed up'

    [IO.File]::WriteAllText($aesthetic, 'local aesthetic')
    $aestheticLog = Invoke-Installer -ClaudeHome $claudeHome
    $aestheticBackups = @(Get-Backups $design 'AESTHETIC.md')
    Assert-True ($aestheticBackups.Count -eq 1) 'Changed AESTHETIC.md should have one backup'
    Assert-True ((Get-Content -LiteralPath $aestheticBackups[0].FullName -Raw) -eq 'local aesthetic') 'AESTHETIC.md backup lost the old content'
    Assert-True ((Get-Content -LiteralPath $aesthetic -Raw) -eq 'repository aesthetic') 'Changed AESTHETIC.md was not replaced'
    Assert-True ($aestheticLog.Contains($aestheticBackups[0].FullName)) 'AESTHETIC.md backup path is missing from the output'

    $conflictSkills = Join-Path $conflictHome 'skills'
    $conflict = Join-Path $conflictSkills $skillName
    [void][IO.Directory]::CreateDirectory($conflict)
    [IO.File]::WriteAllText((Join-Path $conflict 'marker.txt'), 'original directory')
    $conflictLog = Invoke-Installer -ClaudeHome $conflictHome
    Assert-True ($conflictLog -match '同名目标已存在，已跳过') 'Conflict should produce a warning'
    Assert-True (-not (Get-Item -LiteralPath $conflict).LinkType) 'Conflict was replaced without -Force'
    Assert-True ((Get-Content -LiteralPath (Join-Path $conflict 'marker.txt') -Raw) -eq 'original directory') 'Conflict directory content changed'
    Assert-True (@(Get-Backups $conflictSkills $skillName).Count -eq 0) 'Conflict was backed up without -Force'

    $conflictDesign = Join-Path $conflictHome 'design'
    $conflictAesthetic = Join-Path $conflictDesign 'AESTHETIC.md'
    [IO.File]::WriteAllText($conflictAesthetic, 'another local aesthetic')
    $forcedDryRun = Invoke-Installer -ClaudeHome $conflictHome -Force -DryRun
    Assert-True ($forcedDryRun -match '备份' -and $forcedDryRun -match '创建目录联接') 'Forced dry run should describe the replacement'
    Assert-True (-not (Get-Item -LiteralPath $conflict).LinkType) 'Forced dry run replaced a directory'
    Assert-True ((Get-Content -LiteralPath $conflictAesthetic -Raw) -eq 'another local aesthetic') 'Forced dry run rewrote AESTHETIC.md'
    Assert-True (@(Get-Backups $conflictSkills $skillName).Count -eq 0 -and @(Get-Backups $conflictDesign 'AESTHETIC.md').Count -eq 0) 'Forced dry run created a backup'

    $forcedLog = Invoke-Installer -ClaudeHome $conflictHome -Force
    Assert-Junction $conflict $skill
    $skillBackups = @(Get-Backups $conflictSkills $skillName)
    Assert-True ($skillBackups.Count -eq 1) 'Forced replacement should create one skill backup'
    Assert-True ((Get-Content -LiteralPath (Join-Path $skillBackups[0].FullName 'marker.txt') -Raw) -eq 'original directory') 'Skill backup lost the old content'
    Assert-True ($forcedLog.Contains($skillBackups[0].FullName)) 'Skill backup path is missing from the output'

    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    Assert-True ($manifest.Count -eq 22 -and @($manifest.id | Sort-Object -Unique).Count -eq 22) 'Manifest must have 22 unique entries'
    $listHome = Join-Path $sandbox 'Claude 清单'
    $listLog = Invoke-Installer -ClaudeHome $listHome -List
    Assert-True ($listLog -match 'id\s+category\s+installed_locally\s+install\.command') 'List headers are missing'
    $listedIds = [regex]::Matches($listLog, '(?m)^\s*([\w.-]+/[\w.-]+)\s+')
    Assert-True ($listedIds.Count -eq 22) 'List must show 22 entries'
    foreach ($entry in $manifest) {
        Assert-True ($listLog -match ('(?m)^\s*{0}\s+' -f [regex]::Escape($entry.id))) "List omitted $($entry.id)"
    }
    Assert-True ($listLog.Contains('npx impeccable install --providers=claude --scope=global')) 'List omitted the installation command'
    Assert-True (-not [IO.Directory]::Exists($listHome)) 'List created ClaudeHome'
} catch {
    $failure = $_
} finally {
    if ($createdSandbox) {
        try {
            $resolved = (Get-Item -LiteralPath $sandbox -Force).FullName
            if ($resolved -ne $sandbox -or [IO.Path]::GetDirectoryName($resolved) -ne $PSScriptRoot) {
                throw "Unexpected test directory $resolved"
            }
            Remove-TestLinks $resolved
            Remove-Item -LiteralPath $resolved -Recurse -Force
        } catch {
            Write-Warning "Test cleanup failed: $_"
            if (-not $failure) {
                $failure = $_
            }
        }
    }
}

if ($failure) {
    [Console]::Error.WriteLine("$failure`n$($failure.ScriptStackTrace)")
    exit 1
}
Write-Host 'ALL PASS'
exit 0
