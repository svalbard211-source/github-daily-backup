# GitHub Daily Backup - Windows
# Copies every GitHub repository of your account (private ones included) and keeps
# a dated copy of each day. Read-only on GitHub: it never changes anything there.
#
# Usage:  powershell -ExecutionPolicy Bypass -File backup.ps1 [-Destination <folder>] [-KeepDays 30] [-Owner <user-or-org>]

param(
    [string]$Destination = '',   # where dated copies go (default: Google Drive if found, else Documents)
    [int]$KeepDays = 30,         # dated copies older than this are deleted
    [string[]]$Owner = @()       # accounts or organizations to back up (default: your own account)
)

$ErrorActionPreference = 'Continue'
$env:GIT_TERMINAL_PROMPT = '0'   # never wait for a password prompt
$Base    = Join-Path $env:USERPROFILE 'GitHub-Backup'
$Mirrors = Join-Path $Base 'mirrors'
$Today   = Get-Date -Format 'yyyy-MM-dd'

function Find-Exe($name, $fallbacks) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($f in $fallbacks) { if ($f -and (Test-Path $f)) { return $f } }
    return $null
}
$gh  = Find-Exe 'gh'  @("$env:ProgramFiles\GitHub CLI\gh.exe", "$env:LOCALAPPDATA\Programs\GitHub CLI\gh.exe")
$git = Find-Exe 'git' @("$env:ProgramFiles\Git\cmd\git.exe", "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe")

# --- Destination: Google Drive for desktop if present, else Documents ---
if (-not $Destination) {
    foreach ($name in 'My Drive', 'Mon Drive') {   # "mirror" mode keeps Drive in the user folder
        $p = Join-Path $env:USERPROFILE $name
        if (Test-Path $p) { $Destination = Join-Path $p 'GitHub Backup'; break }
    }
}
if (-not $Destination) {
    foreach ($d in Get-PSDrive -PSProvider FileSystem) {
        foreach ($name in 'My Drive', 'Mon Drive', 'Mi unidad', 'Meine Ablage', 'Il mio Drive') {
            $p = Join-Path $d.Root $name
            if (Test-Path $p) { $Destination = Join-Path $p 'GitHub Backup'; break }
        }
        if ($Destination) { break }
    }
}
if (-not $Destination) {
    $docs = [Environment]::GetFolderPath('MyDocuments')
    if (-not $docs) { $docs = Join-Path $env:USERPROFILE 'Documents' }
    $Destination = Join-Path $docs 'GitHub Backup'
}

New-Item -ItemType Directory -Force -Path $Mirrors, $Destination | Out-Null
$LogFile = Join-Path $Destination 'log.txt'
function Log($text) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $text
    Write-Host $line
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
}

Log "=== Start. Destination: $Destination"
if (-not $git) { Log 'ERROR: Git is not installed. Run the installer again.'; exit 1 }
if (-not $gh)  { Log 'ERROR: GitHub CLI (gh) is not installed. Run the installer again.'; exit 1 }

# Accept 'a,b' too (arguments given through -File arrive as plain text)
$Owner = @($Owner | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($Owner.Count -eq 0) {
    $me = & $gh api user --jq .login 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $me) { Log 'ERROR: not signed in to GitHub. Run: gh auth login'; exit 1 }
    $Owner = @($me.Trim())
}

# Let git use the gh sign-in for private repositories
& $gh auth setup-git 2>$null | Out-Null

$repos = @()
foreach ($o in $Owner) {
    $json = & $gh repo list $o --limit 1000 --json nameWithOwner 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $json) { Log "ERROR: cannot list the repositories of $o"; continue }
    $repos += ($json | Out-String | ConvertFrom-Json) | ForEach-Object { $_.nameWithOwner }
}
$repos = @($repos | Select-Object -Unique)
if ($repos.Count -eq 0) { Log 'Nothing to back up.'; exit 1 }

$DayFolder = Join-Path $Destination $Today
New-Item -ItemType Directory -Force -Path $DayFolder | Out-Null

$ok = 0; $failed = @()
foreach ($repo in $repos) {
    $safe   = $repo.Replace('/', '__')
    $mirror = Join-Path $Mirrors "$safe.git"
    try {
        if (-not (Test-Path $mirror)) {
            $out = & $git clone --mirror --quiet "https://github.com/$repo.git" $mirror 2>&1
        } else {
            $out = & $git -C $mirror remote update 2>&1   # no prune: deleted branches are kept
        }
        if ($LASTEXITCODE -ne 0) { throw "git: $($out | Out-String)" }

        $refs = & $git -C $mirror for-each-ref --count=1 2>$null
        if (-not $refs) { Log "  $repo : empty, skipped"; $ok++; continue }

        $bundle = Join-Path $DayFolder "$safe.bundle"
        $out = & $git -C $mirror bundle create $bundle --all 2>&1
        if ($LASTEXITCODE -ne 0) { throw "bundle: $($out | Out-String)" }
        Log ('  {0} : OK ({1:N0} KB)' -f $repo, ((Get-Item $bundle).Length / 1KB))
        $ok++
    } catch {
        $failed += $repo
        Log "  $repo : ERROR $($_.Exception.Message.Trim())"
    }
}

# --- Delete dated copies older than KeepDays ---
$limit = (Get-Date).Date.AddDays(-$KeepDays)
Get-ChildItem $Destination -Directory | Where-Object { $_.Name -match '^\d{4}-\d{2}-\d{2}$' } | ForEach-Object {
    $day = [datetime]::ParseExact($_.Name, 'yyyy-MM-dd', $null)
    if ($day -lt $limit) { Remove-Item $_.FullName -Recurse -Force; Log "  Old copy deleted: $($_.Name)" }
}

$tail = ''
if ($failed) { $tail = ': ' + ($failed -join ', ') }
Log ('=== Done. {0}/{1} repositories saved, {2} error(s){3}' -f $ok, $repos.Count, $failed.Count, $tail)
if ($failed) { exit 2 } else { exit 0 }
