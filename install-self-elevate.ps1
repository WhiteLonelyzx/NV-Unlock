# Self-elevating installer for RTX30 internal unlock
$ErrorActionPreference = 'Stop'
$pkg = 'D:\NV-Unlock-发布\rtx30pkg'
$inst = 'D:\NV-Unlock-资料\06_免U盘解锁\toolkit\rtx30-unlock-windows-toolkit-main\tools\windows\install-internal.ps1'
if (-not (Test-Path $inst)) { Write-Host ('installer not found: ' + $inst) -ForegroundColor Red; Read-Host 'Press Enter'; exit 1 }
if (-not (Test-Path $pkg)) { Write-Host ('package not found: ' + $pkg) -ForegroundColor Red; Read-Host 'Press Enter'; exit 1 }
$cmd = "& '$inst' -PackageDir '$pkg'"
Start-Process powershell -Verb RunAs -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-Command',$cmd)
