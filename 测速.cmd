@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "D:\NV-Unlock-资料\06_免U盘解锁\toolkit\rtx30-unlock-windows-toolkit-main\tools\bench\fp16_gemm_bench.ps1" -DllDir "D:\NV-Unlock-发布\cuda-dlls"
echo.
pause