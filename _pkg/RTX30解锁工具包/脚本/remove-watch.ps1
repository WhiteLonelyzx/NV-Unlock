$ErrorActionPreference = 'Continue'
Stop-ScheduledTask -TaskName 'RTX30-Unlock-Watch' -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName 'RTX30-Unlock-Watch' -Confirm:$false -ErrorAction SilentlyContinue
Get-Process powershell -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like '*unlock-watch*' } | Stop-Process -Force -ErrorAction SilentlyContinue
Write-Host 'watcher removed.'
Read-Host 'Press Enter to close'
