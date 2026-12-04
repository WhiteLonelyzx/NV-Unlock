@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-Command','Unregister-ScheduledTask -TaskName RTX30-Unlock-Watch -Confirm:$false; Write-Host done; Read-Host PressEnter')"
