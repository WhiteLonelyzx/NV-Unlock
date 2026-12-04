# RTX30 unlock watcher (v4): warm the GPU before measuring, judge with per-sample clock
$ErrorActionPreference = 'SilentlyContinue'
$Mutex = New-Object System.Threading.Mutex($false, 'RTX30WatchV5')
if (-not $Mutex.WaitOne(0)) { ('{0}  another instance holds the mutex, exiting' -f (Get-Date -Format 'MM-dd HH:mm:ss')) | Add-Content -Path 'D:\NV-Unlock-发布\watch.log' -Encoding UTF8; exit }

$bench  = 'D:\NV-Unlock-资料\06_免U盘解锁\toolkit\rtx30-unlock-windows-toolkit-main\tools\bench\fp16_gemm_bench.ps1'
$dll    = 'D:\NV-Unlock-发布\cuda-dlls'
$log    = 'D:\NV-Unlock-发布\watch.log'
$thresh = 21.0
$period = 180
$minRunClock = 800
$maxBusy = 60
$lastAlert = [datetime]::MinValue

function Log([string]$m) { ('{0}  {1}' -f (Get-Date -Format 'MM-dd HH:mm:ss'), $m) | Add-Content -Path $log -Encoding UTF8 }

function Get-Tflops {
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $bench -DllDir $dll -Size 4096 -Iters 8 -Warmup 4 -Json 2>$null
  if (-not $out) { return $null }
  try { $j = $out | ConvertFrom-Json; if ($j.ok) { return [double]$j.tflops } } catch {}
  return $null
}

function Get-GpuState {
  $u = nvidia-smi --query-gpu=utilization.gpu,clocks.gr --format=csv,noheader,nounits 2>$null
  if (-not $u) { return @(0,0) }
  $p = $u -split ','
  return @([int]$p[0].Trim(), [int]$p[1].Trim())
}

function Get-LastResume {
  try { (Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Power-Troubleshooter'; Id=1} -MaxEvents 1 -ErrorAction Stop).TimeCreated } catch { [datetime]::MinValue }
}

function Show-Alert {
  Add-Type -AssemblyName System.Windows.Forms
  $msg = "显卡算力解锁似乎已失效。`n`n连续两次检测吞吐都明显低于解锁状态（解锁应约 29+ TFLOPS，锁定约 17）。`n`n通常重启一次就能恢复（解锁器在启动项第一位）。`n`n要现在重启吗？"
  $r = [System.Windows.Forms.MessageBox]::Show($msg, 'RTX 3060 算力解锁 - 疑似掉锁',
    [System.Windows.Forms.MessageBoxButtons]::YesNo,
    [System.Windows.Forms.MessageBoxIcon]::Warning,
    [System.Windows.Forms.MessageBoxDefaultButton]::Button2)
  if ($r -eq 'Yes') { shutdown.exe /r /t 8 /c 'RTX30 解锁：重启以重新应用' }
}

# one probe that also validates the clock it ran at
function Get-ValidSample {
  $t = Get-Tflops
  $st = Get-GpuState
  if (-not $t) { return $null }
  if ($st[1] -lt $minRunClock) { Log ('discard sample {0:N1} TFLOPS: clock {1} MHz too low' -f $t, $st[1]); return $null }
  return $t
}

function Measure {
  Log 'measure: warm-up'
  # warm-up run: raises the clock, result discarded
  [void](Get-Tflops)
  Start-Sleep -Seconds 1
  $s = @()
  1..3 | ForEach-Object { $v = Get-ValidSample; if ($v) { $s += $v } }
  if ($s.Count -lt 2) { return $null }
  $sorted = $s | Sort-Object
  $med = $sorted[[int][math]::Floor($sorted.Count / 2)]
  Log ('probe {0:N1} TFLOPS  samples=[{1}]' -f $med, (($s | ForEach-Object { '{0:N1}' -f $_ }) -join ','))
  return $med
}

Log 'watcher v4 started (period 180s, warm-up + clock-validated samples)'
$lastResume = Get-LastResume
$nextProbe = (Get-Date)
while ($true) {
  $now = (Get-Date)
  $r = Get-LastResume
  if ($r -gt $lastResume -and $r -gt (Get-Date).AddMinutes(-5)) {
    $lastResume = $r
    Log ('resume at ' + $r.ToString('HH:mm:ss') + ' -> settle 25s')
    Start-Sleep -Seconds 25
    $nextProbe = (Get-Date)
  }
  if ($now -ge $nextProbe) {
    $st = Get-GpuState
    Log ("tick: busy={0}% clock={1}MHz" -f $st[0], $st[1])
    if ($st[0] -ge $maxBusy) {
      Log ("skip: GPU busy $($st[0])%")
    } else {
      $med = Measure
      if ($med -and $med -lt $thresh) {
        Log 'low reading -> confirming in 20s'
        Start-Sleep -Seconds 20
        $med2 = Measure
        if ($med2 -and $med2 -lt $thresh) {
          if (((Get-Date) - $lastAlert).TotalMinutes -gt 15) {
            Log 'LOCKED confirmed twice -> alert'
            Show-Alert
            $lastAlert = Get-Date
          } else { Log 'locked confirmed but within dedupe window' }
        } else { Log 'second measurement normal -> not locked' }
      }
    }
    $nextProbe = (Get-Date).AddSeconds($period)
  }
  Start-Sleep -Seconds 30
}
