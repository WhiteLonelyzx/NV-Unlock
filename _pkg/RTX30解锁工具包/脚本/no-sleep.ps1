# Disable sleep / hibernate / fast startup so the dGPU never loses power
$ErrorActionPreference = 'Continue'
Write-Host '=== 1) hibernate off (also disables Fast Startup) ==='
powercfg /hibernate off
Write-Host ''
Write-Host '=== 2) timeouts -> never (AC + DC) ==='
powercfg /change standby-timeout-ac 0
powercfg /change standby-timeout-dc 0
powercfg /change hibernate-timeout-ac 0
powercfg /change hibernate-timeout-dc 0
Write-Host ''
Write-Host '=== 3) lid close -> do nothing ==='
$sub = '4f971e89-eebd-4455-a8de-9e59040e7347'
$lid = '5ca83367-6e45-459f-a27b-476b1d01c936'
powercfg /setacvalueindex SCHEME_CURRENT $sub $lid 0
powercfg /setdcvalueindex SCHEME_CURRENT $sub $lid 0
Write-Host ''
Write-Host '=== 4) power button -> sleep OFF (shutdown instead of sleep) ==='
$pb = '7648efa3-dd9c-4e3e-b566-50f929386280'
powercfg /setacvalueindex SCHEME_CURRENT $sub $pb 3
powercfg /setdcvalueindex SCHEME_CURRENT $sub $pb 3
powercfg /setactive SCHEME_CURRENT
Write-Host ''
Write-Host '=== current ==='
powercfg /query SCHEME_CURRENT $sub $lid | Select-String -Pattern '当前交流|当前直流'
powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE | Select-String -Pattern '当前交流|当前直流'
(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' -ErrorAction SilentlyContinue).HibernateEnabled
Write-Host ''
Write-Host 'Done. Kernel will not enter S3/S4 => the unlock survives as long as power is on.' -ForegroundColor Green
Write-Host 'Note: closing the lid no longer suspends; watch the heat if you put it in a bag.' -ForegroundColor Yellow
Read-Host 'Press Enter to close'
