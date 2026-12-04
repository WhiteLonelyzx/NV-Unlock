# Collect EFI logs + boot config from the RTX30UNLOCK partition (elevated)
$ErrorActionPreference = 'Continue'
$out = 'D:\NV-Unlock-资料\07_诊断\efi-logs'
New-Item -ItemType Directory -Force -Path $out | Out-Null

$p = Get-Partition -DiskNumber 0 | Where-Object { $_.GptType -eq '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' -and $_.Size -gt 400MB -and $_.Size -lt 700MB } | Select-Object -First 1
if (-not $p) { Write-Host 'partition not found' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }

Add-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\' -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500

Write-Host '=== Z: tree ==='
Get-ChildItem 'Z:\' -Recurse -Force -ErrorAction SilentlyContinue | Select-Object @{n='Rel';e={$_.FullName.Substring(2)}},Length,LastWriteTime | Format-Table -AutoSize

Write-Host '=== copying files ==='
Get-ChildItem 'Z:\RTX-UNLOCK' -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '*.bin' } | Copy-Item -Destination $out -Force -ErrorAction SilentlyContinue
Get-ChildItem $out -Recurse -File | Select-Object Name,Length | Format-Table -AutoSize

Write-Host '=== boot config ==='
bcdedit /enum firmware *> (Join-Path $out 'bcd-firmware.txt')
bcdedit /enum '{fwbootmgr}' *> (Join-Path $out 'bcd-fwbootmgr.txt')
Write-Host 'bcd dumps saved'

Remove-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\' -ErrorAction SilentlyContinue
Write-Host ('done -> ' + $out) -ForegroundColor Green
Read-Host 'Press Enter to close'
