$ErrorActionPreference = 'Stop'
# single source of truth: drop the old resume-only task
Stop-ScheduledTask -TaskName 'RTX30-Unlock-ResumeAlert' -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName 'RTX30-Unlock-ResumeAlert' -Confirm:$false -ErrorAction SilentlyContinue
Remove-Item 'C:\ProgramData\rtx30\resume-alert.ps1' -Force -ErrorAction SilentlyContinue

$user = "$env:USERDOMAIN\$env:USERNAME"
$xml = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo><Description>RTX30 unlock watcher (poll + resume aware)</Description></RegistrationInfo>
  <Triggers><LogonTrigger><Enabled>true</Enabled><UserId>__USER__</UserId></LogonTrigger></Triggers>
  <Principals><Principal id="Author"><UserId>__USER__</UserId><LogonType>InteractiveToken</LogonType><RunLevel>LeastPrivilege</RunLevel></Principal></Principals>
  <Settings><MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy><DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries><StopIfGoingOnBatteries>false</StopIfGoingOnBatteries><AllowHardTerminate>true</AllowHardTerminate><StartWhenAvailable>true</StartWhenAvailable><ExecutionTimeLimit>PT0S</ExecutionTimeLimit><RestartOnFailure><Interval>PT1M</Interval><Count>3</Count></RestartOnFailure><Enabled>true</Enabled><Hidden>false</Hidden></Settings>
  <Actions Context="Author"><Exec><Command>powershell.exe</Command><Arguments>-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\ProgramData\rtx30\unlock-watch.ps1"</Arguments></Exec></Actions>
</Task>
"@
$xml = $xml -replace '__USER__', $user
Register-ScheduledTask -TaskName 'RTX30-Unlock-Watch' -Xml $xml -Force | Out-Null
Start-ScheduledTask -TaskName 'RTX30-Unlock-Watch'
Start-Sleep -Seconds 2
Get-ScheduledTask -TaskName 'RTX30-Unlock-Watch','RTX30-Unlock-ResumeAlert' -ErrorAction SilentlyContinue | Select-Object TaskName,State | Format-Table -AutoSize
Write-Host 'merged watcher active; log: D:\NV-Unlock-发布\watch.log' -ForegroundColor Green
Read-Host 'Press Enter to close'
