# Restore sleep / hibernate defaults
$ErrorActionPreference = 'Continue'
powercfg /hibernate on
powercfg /change standby-timeout-ac 30
powercfg /change standby-timeout-dc 15
powercfg /change hibernate-timeout-ac 180
powercfg /change hibernate-timeout-dc 120
$sub = '4f971e89-eebd-4455-a8de-9e59040e7347'
$lid = '5ca83367-6e45-459f-a27b-476b1d01c936'
powercfg /setacvalueindex SCHEME_CURRENT $sub $lid 1
powercfg /setdcvalueindex SCHEME_CURRENT $sub $lid 1
powercfg /setactive SCHEME_CURRENT
Write-Host 'Sleep/hibernate restored (lid = sleep).' -ForegroundColor Green
Read-Host 'Press Enter to close'
