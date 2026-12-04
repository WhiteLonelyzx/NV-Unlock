# Set NoDefaultDriveLetter on the RTX30UNLOCK partition (elevated)
$ErrorActionPreference = 'Stop'
$p = Get-Partition -DiskNumber 0 | Where-Object { $_.GptType -eq '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' -and $_.Size -gt 400MB -and $_.Size -lt 700MB } | Select-Object -First 1
if (-not $p) { Write-Host 'partition not found' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
Write-Host ('before: IsHidden={0} NoDefaultDriveLetter={1} DriveLetter={2}' -f $p.IsHidden, $p.NoDefaultDriveLetter, $p.DriveLetter)
Set-Partition -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber -NoDefaultDriveLetter `$true
$q = Get-Partition -DiskNumber $p.DiskNumber -PartitionNumber $p.PartitionNumber
Write-Host ('after : IsHidden={0} NoDefaultDriveLetter={1} DriveLetter={2}' -f $q.IsHidden, $q.NoDefaultDriveLetter, $q.DriveLetter)
Write-Host 'DONE - this partition will never take a drive letter.' -ForegroundColor Green
Read-Host 'Press Enter to close'
