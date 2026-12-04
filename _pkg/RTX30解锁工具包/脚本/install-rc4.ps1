# Install the rc4 GA10x layout into a new hidden 512MB FAT32 partition + boot entry (elevated)
$ErrorActionPreference = 'Stop'
$src = 'D:\NV-Unlock-发布\rc4root'

if (-not (Test-Path (Join-Path $src 'EFI\BOOT\BOOTX64.EFI'))) { throw 'EFI missing in rc4root' }

Write-Host '=== 1/5 shrink C: by 512 MB ==='
$c = Get-Partition -DriveLetter C
$newSize = $c.Size - 512MB
Resize-Partition -DriveLetter C -Size $newSize
Write-Host ('C: now {0:N0} MB' -f ((Get-Partition -DriveLetter C).Size/1MB))

Write-Host '=== 2/5 create ESP-type FAT32 partition ==='
$p = New-Partition -DiskNumber 0 -UseMaximumSize -GptType '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}'
Start-Sleep -Milliseconds 500
Format-Volume -Partition $p -FileSystem FAT32 -NewFileSystemLabel 'RTX30UNLOCK' -Confirm:$false | Out-Null
Add-PartitionAccessPath -DiskNumber 0 -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\'
Start-Sleep -Milliseconds 800
Write-Host ('partition #{0} {1:N0} MB -> Z:' -f $p.PartitionNumber, ($p.Size/1MB))

Write-Host '=== 3/5 copy layout ==='
& xcopy "$src\*" 'Z:\' /E /H /Y /Q | Out-Null
$ok = Test-Path 'Z:\EFI\BOOT\BOOTX64.EFI'
Write-Host ('EFI copied: ' + $ok)
if (-not $ok) { throw 'copy failed' }
Get-ChildItem 'Z:\' | Select-Object Name,Length | Format-Table -AutoSize

Write-Host '=== 4/5 create boot entry ==='
$copyOut = (bcdedit /copy '{bootmgr}' /d 'RTX30 UNLOCK') -join ' '
Write-Host $copyOut
$g = [regex]::Match($copyOut, '\{[0-9a-fA-F-]{36}\}').Value
if (-not $g) { throw 'could not parse new GUID' }
Write-Host ('new entry: ' + $g)
bcdedit /set $g device 'partition=Z:'
bcdedit /set $g path '\EFI\BOOT\BOOTX64.EFI'
bcdedit /set '{fwbootmgr}' displayorder $g /addfirst
bcdedit /enum '{fwbootmgr}'

Write-Host '=== 5/5 hide partition ==='
Remove-PartitionAccessPath -DiskNumber 0 -PartitionNumber $p.PartitionNumber -AccessPath 'Z:\'
Set-Partition -DiskNumber 0 -PartitionNumber $p.PartitionNumber -NoDefaultDriveLetter $true
Write-Host 'done'

Get-Partition -DiskNumber 0 | Select-Object PartitionNumber,DriveLetter,@{n='MB';e={[math]::Round($_.Size/1MB,0)}},Type | Format-Table -AutoSize
Read-Host 'Press Enter to close'
