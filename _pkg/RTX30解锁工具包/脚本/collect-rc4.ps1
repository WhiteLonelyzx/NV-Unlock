# Dump the RTX30UNLOCK partition root (rc4 layout) + copy all non-binary files
$ErrorActionPreference = 'Continue'
$out = 'D:\NV-Unlock-资料\07_诊断\rc4-logs'
New-Item -ItemType Directory -Force -Path $out | Out-Null

$p = Get-Partition -DiskNumber 0 | Where-Object { $_.GptType -eq '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' -and $_.Size -gt 400MB -and $_.Size -lt 700MB } | Select-Object -First 1
if (-not $p) { Write-Host 'partition not found' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }

Add-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\' -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 600

Write-Host '=== root listing ==='
Get-ChildItem 'Z:\' -Recurse -Force -ErrorAction SilentlyContinue | Select-Object @{n='Rel';e={$_.FullName.Substring(2)}},Length,LastWriteTime | Format-Table -AutoSize

Write-Host '=== copying text/log/json ==='
Get-ChildItem 'Z:\' -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in '.log','.txt','.json','.TXT','.LOG' -or $_.Length -lt 200000 } | ForEach-Object {
  $t = Join-Path $out $_.Name
  try { Copy-Item $_.FullName $t -Force -ErrorAction Stop; Write-Host ('  copied ' + $_.Name) } catch {}
}

Remove-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\' -ErrorAction SilentlyContinue
Write-Host ('done -> ' + $out) -ForegroundColor Green
Read-Host 'Press Enter to close'
