@echo off
setlocal
cd /d "%~dp0"
where pwsh >nul 2>&1
if %ERRORLEVEL%==0 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0Launch_CS2_Reflex2_Offline.ps1" -Renderer vulkan -ShowIndicator
) else (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Launch_CS2_Reflex2_Offline.ps1" -Renderer vulkan -ShowIndicator
)
echo.
pause
