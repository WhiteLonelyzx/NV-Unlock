# Self-elevating status check
$ErrorActionPreference = 'Stop'
$st = 'D:\NV-Unlock-资料\06_免U盘解锁\toolkit\rtx30-unlock-windows-toolkit-main\tools\windows\status.ps1'
if (-not (Test-Path $st)) { Write-Host 'status.ps1 not found' -ForegroundColor Red; Read-Host 'Press Enter'; exit 1 }
Start-Process powershell -Verb RunAs -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-File',$st,'-Deep')
