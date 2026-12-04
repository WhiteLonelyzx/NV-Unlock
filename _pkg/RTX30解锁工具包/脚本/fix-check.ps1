$ErrorActionPreference = 'Stop'
$user = "$env:USERDOMAIN\$env:USERNAME"
$start = (Get-Date).AddMinutes(-10).ToString('yyyy-MM-ddTHH:mm:ss')
$xml = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo><Description>RTX30 unlock check every 3 minutes</Description></RegistrationInfo>
  <Triggers>
    <LogonTrigger><Enabled>true</Enabled><UserId>__USER__</UserId></LogonTrigger>
    <TimeTrigger><StartBoundary>__START__</StartBoundary><Enabled>true</Enabled><Repetition><Interval>PT3M</Interval><Duration>P7D</Duration><StopAtDurationEnd>false</StopAtDurationEnd></Repetition></TimeTrigger>
  </Triggers>
  <Principals><Principal id="Author"><UserId>__USER__</UserId><LogonType>InteractiveToken</LogonType><RunLevel>LeastPrivilege</RunLevel></Principal></Principals>
  <Settings><MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy><DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries><StopIfGoingOnBatteries>false</StopIfGoingOnBatteries><AllowHardTerminate>true</AllowHardTerminate><StartWhenAvailable>true</StartWhenAvailable><ExecutionTimeLimit>PT10M</ExecutionTimeLimit><Enabled>true</Enabled><Hidden>false</Hidden></Settings>
  <Actions Context="Author"><Exec><Command>powershell.exe</Command><Arguments>-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\ProgramData\rtx30\unlock-check.ps1"</Arguments></Exec></Actions>
</Task>
"@
$xml = $xml -replace '__USER__', $user -replace '__START__', $start
Register-ScheduledTask -TaskName 'RTX30-Unlock-Check' -Xml $xml -Force | Out-Null
Get-ScheduledTaskInfo -TaskName 'RTX30-Unlock-Check' | Select-Object LastRunTime,NextRunTime | Format-List