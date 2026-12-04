# Run ssdiag elevated and save output
$ErrorActionPreference = 'Continue'
$out = 'D:\NV-Unlock-资料\07_诊断'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$cands = @(
  (Join-Path $PSScriptRoot 'ssdiag-0.8.5.exe'),
  (Join-Path $PSScriptRoot '工具\ssdiag-0.8.5.exe'),
  'D:\NV-Unlock-发布\ssdiag-0.8.5.exe',
  'D:\NV-Unlock-发布\工具\ssdiag-0.8.5.exe'
)
$exe = $cands | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $exe) { Write-Host 'ssdiag-0.8.5.exe not found (put it next to this script or in D:\NV-Unlock-发布)' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
Write-Host ('using: ' + $exe)
& $exe 2>&1 | Tee-Object -FilePath (Join-Path $out 'ssdiag.txt') | Select-Object -Last 45
Read-Host 'Press Enter to close'
