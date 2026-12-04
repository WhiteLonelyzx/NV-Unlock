# Add DEBUG.ON to the RTX30UNLOCK partition (elevated)
$ErrorActionPreference = 'Stop'

$p = Get-Partition -DiskNumber 0 | Where-Object { $_.GptType -eq '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' -and $_.Size -gt 400MB -and $_.Size -lt 700MB } | Select-Object -First 1
if (-not $p) { Write-Host 'RTX30UNLOCK partition not found' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
Write-Host ('partition: disk {0} #{1}  {2:N0} MB' -f $p.DiskNumber, $p.PartitionNumber, ($p.Size/1MB))

if ($p.DriveLetter) { Write-Host ('already has letter ' + $p.DriveLetter) }
else {
  Add-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\'
  Write-Host 'mounted as Z:'
}

New-Item -ItemType Directory -Force -Path 'Z:\RTX-UNLOCK' | Out-Null
New-Item -ItemType File -Force -Path 'Z:\RTX-UNLOCK\DEBUG.ON' | Out-Null
Write-Host 'DEBUG.ON created:'
Get-ChildItem 'Z:\RTX-UNLOCK' | Select-Object Name,Length | Format-Table -AutoSize

Write-Host '--- set GPT no-automount ---'
$dp = Join-Path $env:TEMP 'rtx30-attr.dp'
@('select disk ' + $p.DiskNumber, 'select partition ' + $p.PartitionNumber, 'gpt attributes=0x8000000000000000', 'exit') -join "`r`n" | Set-Content -Path $dp -Encoding ascii
$out = & diskpart /s $dp 2>&1 | Out-String
Write-Host ($out -replace '\s+',' ')
Remove-Item $dp -Force -ErrorAction SilentlyContinue

Remove-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\'
Write-Host 'unmounted Z:'
Write-Host ''
Write-Host 'DONE. Reboot: the unlocker will run, press U once when asked.' -ForegroundColor Green
Read-Host 'Press Enter to close'
