# Manual rollback: delete the RTX30 UNLOCK firmware entry by GUID, then the 512MB partition
$ErrorActionPreference = 'Continue'
$g   = '{3a03ab8e-7232-11f1-b7b2-f0d14b73a0b4}'
$out = 'D:\NV-Unlock-资料\07_诊断'
New-Item -ItemType Directory -Force -Path $out | Out-Null

Write-Host '=== bcdedit before ==='
bcdedit /enum firmware *> (Join-Path $out 'bcd-firmware-before.txt')
$all = bcdedit /enum all 2>&1 | Out-String
$all | Set-Content (Join-Path $out 'bcd-all-before.txt') -Encoding UTF8
$block = ($all -split '(?:\r?\n){2,}' | Where-Object { $_ -match [regex]::Escape($g) })
if ($block) { '--- entry block ---'; $block } else { 'ENTRY NOT FOUND in bcdedit /enum all' }

Write-Host '=== removing displayorder ==='
bcdedit /set '{fwbootmgr}' displayorder $g /remove
Write-Host '=== deleting entry ==='
bcdedit /delete $g /f

Write-Host '=== firmware order after ==='
bcdedit /enum '{fwbootmgr}'

Write-Host '=== deleting partition 4 ==='
$p = Get-Partition -DiskNumber 0 -PartitionNumber 4 -ErrorAction SilentlyContinue
if ($p -and $p.Size -gt 400MB -and $p.Size -lt 700MB) {
  Remove-Partition -DiskNumber 0 -PartitionNumber 4 -Confirm:$false -ErrorAction Stop
  Write-Host 'partition removed'
} else { Write-Host 'partition 4 not the 512MB one - skipped' }

Write-Host '=== extending C: ==='
try {
  $max = (Get-PartitionSupportedSize -DriveLetter C).SizeMax
  Resize-Partition -DriveLetter C -Size $max -ErrorAction Stop
  Write-Host 'C: extended'
} catch { Write-Host ('extend failed: ' + $_.Exception.Message) }

Write-Host '=== final ==='
Get-Partition -DiskNumber 0 | Select-Object PartitionNumber,DriveLetter,@{n='MB';e={[math]::Round($_.Size/1MB,0)}},Type | Format-Table -AutoSize
Write-Host ('C: free = ' + [math]::Round((Get-PSDrive C).Free/1GB,2) + ' GB')
Read-Host 'Press Enter to close'
