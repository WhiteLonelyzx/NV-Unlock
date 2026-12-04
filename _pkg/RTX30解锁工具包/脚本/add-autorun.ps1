# Create the auto-run marker on the RTX30UNLOCK partition
$ErrorActionPreference = 'Continue'
$p = Get-Partition -DiskNumber 0 | Where-Object { $_.GptType -eq '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' -and $_.Size -gt 400MB -and $_.Size -lt 700MB } | Select-Object -First 1
if (-not $p) { Write-Host 'partition not found' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
Add-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\' -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 600
New-Item -ItemType File -Force -Path 'Z:\i_know_what_i_am_doing.txt' | Out-Null
Write-Host 'marker created:'
Get-ChildItem 'Z:\' -Filter 'i_know*' | Select-Object Name,Length | Format-Table -AutoSize
Remove-PartitionAccessPath -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\' -ErrorAction SilentlyContinue
Write-Host 'Done. Next cold boot: 5s auto-run (any key aborts).' -ForegroundColor Green
Read-Host 'Press Enter to close'
