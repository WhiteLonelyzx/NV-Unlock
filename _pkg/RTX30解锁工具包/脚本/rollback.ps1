# Roll back the RTX30 internal install (elevated)
$ErrorActionPreference = 'Continue'
$t = 'D:\NV-Unlock-资料\06_免U盘解锁\toolkit\rtx30-unlock-windows-toolkit-main\tools\windows\remove-internal.ps1'
if (-not (Test-Path $t)) { Write-Host 'remove-internal.ps1 not found' -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
& $t -DeletePartition -ExtendSystem
Write-Host ''
Write-Host '--- partitions now ---'
Get-Partition -DiskNumber 0 | Select-Object PartitionNumber,DriveLetter,@{n='MB';e={[math]::Round($_.Size/1MB,0)}},Type | Format-Table -AutoSize
Write-Host ('C: free = ' + [math]::Round((Get-PSDrive C).Free/1GB,2) + ' GB')
Read-Host 'Press Enter to close'
