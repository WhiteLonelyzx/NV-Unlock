# RTX30 unlock check (single shot, run by Task Scheduler every 3 minutes)
$ErrorActionPreference = 'SilentlyContinue'
$bench  = 'D:\NV-Unlock-资料\06_免U盘解锁\toolkit\rtx30-unlock-windows-toolkit-main\tools\bench\fp16_gemm_bench.ps1'
$dll    = 'D:\NV-Unlock-发布\cuda-dlls'
$log    = 'D:\NV-Unlock-发布\watch.log'
$stamp  = 'D:\NV-Unlock-发布\last-alert.txt'
$thresh = 21.0
$maxBusy = 60

function Log([string]$m) { ('{0}  {1}' -f (Get-Date -Format 'MM-dd HH:mm:ss'), $m) | Add-Content -Path $log -Encoding UTF8 }
function State {
  $u = nvidia-smi --query-gpu=utilization.gpu,clocks.gr --format=csv,noheader,nounits 2>$null
  if (-not $u) { return @(0,0) }
  $p = $u -split ','
  return @([int]$p[0].Trim(), [int]$p[1].Trim())
}
function Tflops {
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $bench -DllDir $dll -Size 4096 -Iters 8 -Warmup 4 -Json 2>$null
  if (-not $out) { return $null }
  try { $j = $out | ConvertFrom-Json; if ($j.ok) { return [double]$j.tflops } } catch {}
  return $null
}
function Sample {
  $t = Tflops
  $st = State
  if (-not $t) { return $null }
  if ($st[1] -lt 800) { Log ('discard {0:N1} TFLOPS @ {1}MHz' -f $t, $st[1]); return $null }
  return $t
}

$st = State
if ($st[0] -ge $maxBusy) { Log ("skip: GPU busy $($st[0])%"); exit }

[void](Tflops)
Start-Sleep -Milliseconds 800
$s = @()
1..3 | ForEach-Object { $v = Sample; if ($v) { $s += $v } }
if ($s.Count -lt 2) { Log 'not enough valid samples this round'; exit }
$sorted = $s | Sort-Object
$med = $sorted[[int][math]::Floor($sorted.Count / 2)]
Log ('probe {0:N1} TFLOPS  samples=[{1}]' -f $med, (($s | ForEach-Object { '{0:N1}' -f $_ }) -join ','))

if ($med -lt $thresh) {
  Start-Sleep -Seconds 10
  $v2 = Sample
  if ($v2 -and $v2 -lt $thresh) {
    $last = $null
    if (Test-Path $stamp) { $last = (Get-Item $stamp).LastWriteTime }
    if ($last -and ((Get-Date) - $last).TotalMinutes -lt 15) { Log 'locked confirmed, within dedupe window'; exit }
    Log ("LOCKED confirmed ({0:N1} then {1:N1}) -> alert" -f $med, $v2)
    Set-Content -Path $stamp -Value (Get-Date -Format o)
    Add-Type -AssemblyName System.Windows.Forms
    $msg = "显卡算力解锁似乎已失效。`n`n连续两次检测吞吐都低于解锁状态（解锁应约 29+ TFLOPS，锁定约 17）。`n`n通常重启一次就能恢复（解锁器在启动项第一位）。`n`n要现在重启吗？"
    $r = [System.Windows.Forms.MessageBox]::Show($msg, 'RTX 3060 算力解锁 - 疑似掉锁',
      [System.Windows.Forms.MessageBoxButtons]::YesNo,
      [System.Windows.Forms.MessageBoxIcon]::Warning,
      [System.Windows.Forms.MessageBoxDefaultButton]::Button2)
    if ($r -eq 'Yes') { shutdown.exe /r /t 8 /c 'RTX30 解锁：重启以重新应用' }
  } else { Log 'first low reading, second was normal -> no alert' }
}
