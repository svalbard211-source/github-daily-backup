# GitHub Daily Backup - removes the daily task. Your existing copies are kept.
Unregister-ScheduledTask -TaskName 'GitHub Daily Backup' -Confirm:$false -ErrorAction SilentlyContinue
Write-Host 'The daily backup is turned off. Your existing copies were not touched.'
Write-Host "You can delete $env:USERPROFILE\GitHub-Backup and the 'GitHub Backup' folder yourself if you want."
Read-Host 'Press Enter to close'
