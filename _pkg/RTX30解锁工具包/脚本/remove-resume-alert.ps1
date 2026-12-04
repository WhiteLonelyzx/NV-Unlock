$ErrorActionPreference = 'Continue'
Unregister-ScheduledTask -TaskName 'RTX30-Unlock-ResumeAlert' -Confirm:$false -ErrorAction SilentlyContinue
Remove-Item 'C:\ProgramData\rtx30\resume-alert.ps1' -Force -ErrorAction SilentlyContinue
Write-Host 'removed.' -ForegroundColor Green
Read-Host 'Press Enter to close'
