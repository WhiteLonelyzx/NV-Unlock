# RTX30 internal unlock - elevated one-shot (install with -SkipHide, then hide partition)
$ErrorActionPreference = 'Continue'
$pkg   = 'D:\NV-Unlock-发布\rtx30pkg'
$tools = 'D:\NV-Unlock-资料\06_免U盘解锁\toolkit\rtx30-unlock-windows-toolkit-main\tools\windows'
$inst  = Join-Path $tools 'install-internal.ps1'

if (-not (Test-Path $inst)) { Write-Host 'installer missing' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
if (-not (Test-Path $pkg))  { Write-Host 'package missing'  -ForegroundColor Red; Read-Host 'Enter'; exit 1 }

Write-Host '=== step 1/2: install (SkipHide) ===' -ForegroundColor Cyan
$p = Start-Process powershell -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',$inst,'-PackageDir',$pkg,'-SkipHide') -Wait -PassThru -NoNewWindow
Write-Host ('install exit code: ' + $p.ExitCode)
if ($p.ExitCode -ne 0) { Write-Host 'install failed - see log above' -ForegroundColor Red; Read-Host 'Enter'; exit $p.ExitCode }

Write-Host '=== step 2/2: hide partition ===' -ForegroundColor Cyan
try {
  $v = Get-Volume -FileSystemLabel 'RTX30UNLOCK' -ErrorAction Stop
  $part = Get-Partition -DriveLetter $v.DriveLetter -ErrorAction Stop
  $ap = ($v.DriveLetter + ':\')
  Remove-PartitionAccessPath -DiskNumber $part.DiskNumber -PartitionNumber $part.PartitionNumber -AccessPath $ap -ErrorAction Stop
  Set-Partition -DiskNumber $part.DiskNumber -PartitionNumber $part.PartitionNumber -IsHidden $true -ErrorAction Stop
  Write-Host 'partition hidden (no letter, GPT hidden attribute)' -ForegroundColor Green
} catch {
  Write-Host ('hide failed (not fatal): ' + $_.Exception.Message) -ForegroundColor Yellow
}

Write-Host ''
Write-Host 'DONE. Reboot now: firmware -> unlocker -> Windows.' -ForegroundColor Green
Read-Host 'Press Enter to close'
