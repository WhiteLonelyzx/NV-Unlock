
$dir = "D:\NV-Unlock-资料\07_诊断"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$csv = Join-Path $dir "gpu-monitor.csv"
"time,gpu_util,vram_used,vram_free,temp,clock,power,pstate,free_ram_gb" | Out-File -FilePath $csv -Encoding utf8
for ($i = 0; $i -lt 900; $i++) {
  $s = (nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.free,temperature.gpu,clocks.gr,power.draw,pstate --format=csv,noheader,nounits) -join ","
  $os = Get-CimInstance Win32_OperatingSystem
  "$(Get-Date -Format HH:mm:ss),$s,$([math]::Round($os.FreePhysicalMemory/1MB,2))" | Out-File -FilePath $csv -Append -Encoding utf8
  Start-Sleep -Seconds 2
}
