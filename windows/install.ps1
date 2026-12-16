# GitHub Daily Backup - Windows installer
# 1. Installs Git and GitHub CLI if missing (with winget).
# 2. Signs you in to GitHub (a browser window opens).
# 3. Copies backup.ps1 to your user folder and schedules it every day at 12:00.
# 4. Runs a first backup right away.
#
# To uninstall: double-click uninstall-windows.cmd

$ErrorActionPreference = 'Continue'   # native tools write to stderr; errors are checked by hand
$TaskName = 'GitHub Daily Backup'
$Here     = Split-Path -Parent $MyInvocation.MyCommand.Path
$Home2    = Join-Path $env:USERPROFILE 'GitHub-Backup'

function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function Ensure-Tool($exe, $wingetId, $label) {
    if (Get-Command $exe -ErrorAction SilentlyContinue) { return }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw "$label is missing and winget is not available. Install $label by hand, then run this again."
    }
    Write-Host "Installing $label..."
    winget install --id $wingetId -e --silent --accept-source-agreements --accept-package-agreements | Out-Host
    Refresh-Path
    if (-not (Get-Command $exe -ErrorAction SilentlyContinue)) {
        throw "$label was installed but is not found yet. Close this window and run the installer again."
    }
}

try {
    Write-Host ''
    Write-Host '=== GitHub Daily Backup ===' -ForegroundColor Cyan
    Ensure-Tool 'git' 'Git.Git' 'Git'
    Ensure-Tool 'gh'  'GitHub.cli' 'GitHub CLI'

    & gh auth status 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host ''
        Write-Host 'Sign in to GitHub: a browser window will open. Follow the steps there.' -ForegroundColor Yellow
        & gh auth login --hostname github.com --git-protocol https --web
        if ($LASTEXITCODE -ne 0) { throw 'GitHub sign-in did not finish.' }
    }
    $me = & gh api user --jq .login
    if ($LASTEXITCODE -ne 0 -or -not $me) { throw 'Cannot read your GitHub account. Run the installer again.' }
    $me = $me.Trim()
    Write-Host "Signed in as $me."

    New-Item -ItemType Directory -Force -Path $Home2 | Out-Null
    $Script = Join-Path $Home2 'backup.ps1'
    Copy-Item (Join-Path $Here 'backup.ps1') $Script -Force -ErrorAction Stop

    $action   = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$Script`""
    $trigger  = New-ScheduledTaskTrigger -Daily -At 12:00
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 2)
    Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings `
        -Description 'Daily copy of all your GitHub repositories.' -Force -ErrorAction Stop | Out-Null
    Write-Host "Scheduled every day at 12:00 (or at the next start-up if the PC was off)."

    Write-Host ''
    Write-Host 'Running a first backup now...' -ForegroundColor Cyan
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Script
    Write-Host ''
    Write-Host 'All set. Your copies and log.txt are in the folder shown above.' -ForegroundColor Green
} catch {
    Write-Host ''
    Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ''
Read-Host 'Press Enter to close'
