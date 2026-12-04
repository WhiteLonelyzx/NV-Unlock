# Disable NVIDIA runtime D3 (RTD3) + PCIe ASPM so the dGPU is not powered down after handoff
$ErrorActionPreference = 'Continue'
$class = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
Get-ChildItem $class -ErrorAction SilentlyContinue | ForEach-Object {
  $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
  if ($p.DriverDesc -like '*NVIDIA*') {
    $old = $p.EnableRuntimePowerManagement
    Write-Host ('key  : ' + $_.PSChildName + '  ' + $p.DriverDesc)
    Write-Host ('old  : EnableRuntimePowerManagement = ' + $(if ($null -eq $old) { '(absent)' } else { $old }))
    New-ItemProperty -Path $_.PSPath -Name 'EnableRuntimePowerManagement' -PropertyType DWord -Value 0 -Force | Out-Null
    Write-Host ('new  : EnableRuntimePowerManagement = ' + (Get-ItemProperty $_.PSPath).EnableRuntimePowerManagement) -ForegroundColor Green
  }
}

Write-Host ''
Write-Host '=== PCIe ASPM -> Off (AC + DC) ==='
$sub = '501a4d13-42af-4429-9fd1-a8218c268e20'
$aspm = 'ee12f906-d277-404b-b6da-e5fa1a576df5'
powercfg /setacvalueindex SCHEME_CURRENT $sub $aspm 0
powercfg /setdcvalueindex SCHEME_CURRENT $sub $aspm 0
powercfg /setactive SCHEME_CURRENT
powercfg /query SCHEME_CURRENT $sub $aspm | Select-String -Pattern '当前交流|当前直流|Current AC|Current DC'

Write-Host ''
Write-Host 'Reboot (full power off). After that the dGPU stays powered.' -ForegroundColor Green
Read-Host 'Press Enter to close'
