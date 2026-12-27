@echo off
setlocal enabledelayedexpansion

set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
set "SRC=%ROOT%\src"
set "BIN=%ROOT%\bin"
set "OBJ=%ROOT%\build_obj"

if not exist "%BIN%" mkdir "%BIN%"
if not exist "%OBJ%" mkdir "%OBJ%"

REM Step 1: Regenerate export forwarding tables if --regen is passed or missing
set "NEED_GEN=0"
if /I "%~1"=="--regen" set "NEED_GEN=1"
if not exist "%SRC%\d3d11_forwards.asm" set "NEED_GEN=1"
if not exist "%SRC%\vulkan_forwards.asm" set "NEED_GEN=1"

if "%NEED_GEN%"=="1" (
    echo [1/4] Generating export forwarding tables from System32 DLLs...
    python "%SRC%\generate_exports.py"
    if errorlevel 1 (
        echo [ERROR] Export generation failed. Install Python + pefile ^(pip install pefile^) or use pre-generated src\*.asm files.
        exit /b 1
    )
) else (
    echo [1/4] Using existing export forwarding tables in src\ ^(pass --regen to rebuild from System32^).
)

REM Step 2: Locate Visual Studio / MSVC x64 Build Tools via vswhere
echo [2/4] Locating Visual Studio x64 C++ toolchain...
set "VCVARS="
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if exist "%VSWHERE%" (
    for /f "usebackq delims=" %%I in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
        if exist "%%I\VC\Auxiliary\Build\vcvars64.bat" set "VCVARS=%%I\VC\Auxiliary\Build\vcvars64.bat"
    )
)
if not defined VCVARS (
    for %%P in (
        "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
        "%ProgramFiles%\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
        "%ProgramFiles%\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat"
        "%ProgramFiles%\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat"
        "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
    ) do (
        if exist %%~P set "VCVARS=%%~P"
    )
)
if not defined VCVARS (
    echo [ERROR] Could not find Visual Studio x64 Build Tools ^(vcvars64.bat^).
    echo         Install "Desktop development with C++" via Visual Studio Installer.
    exit /b 1
)
call "%VCVARS%" >nul
if errorlevel 1 exit /b 1

echo [3/4] Building bin\d3d11_proxy.dll...
ml64 /nologo /c /Fo"%OBJ%\d3d11_forwards.obj" "%SRC%\d3d11_forwards.asm"
if errorlevel 1 exit /b 1
cl /nologo /O2 /MT /EHsc /W3 /std:c++17 /guard:cf /DPROXY_D3D11=1 /c /Fo"%OBJ%\reflex2_d3d11.obj" "%SRC%\reflex2_proxy.cpp"
if errorlevel 1 exit /b 1
link /nologo /DLL /GUARD:CF /DEBUG:NONE /BREPRO /DEF:"%SRC%\d3d11_proxy.def" /OUT:"%BIN%\d3d11_proxy.dll" /IMPLIB:"%OBJ%\d3d11_proxy.lib" "%OBJ%\reflex2_d3d11.obj" "%OBJ%\d3d11_forwards.obj" user32.lib dxguid.lib version.lib kernel32.lib
if errorlevel 1 exit /b 1

echo [4/4] Building bin\vulkan_proxy.dll...
ml64 /nologo /c /Fo"%OBJ%\vulkan_forwards.obj" "%SRC%\vulkan_forwards.asm"
if errorlevel 1 exit /b 1
cl /nologo /O2 /MT /EHsc /W3 /std:c++17 /guard:cf /DPROXY_VULKAN=1 /c /Fo"%OBJ%\reflex2_vulkan.obj" "%SRC%\reflex2_proxy.cpp"
if errorlevel 1 exit /b 1
link /nologo /DLL /GUARD:CF /DEBUG:NONE /BREPRO /DEF:"%SRC%\vulkan_proxy.def" /OUT:"%BIN%\vulkan_proxy.dll" /IMPLIB:"%OBJ%\vulkan_proxy.lib" "%OBJ%\reflex2_vulkan.obj" "%OBJ%\vulkan_forwards.obj" user32.lib version.lib kernel32.lib
if errorlevel 1 exit /b 1

REM Clean temporary build objects so repo stays tidy
rmdir /S /Q "%OBJ%" >nul 2>&1

echo [DONE] Built bin\d3d11_proxy.dll and bin\vulkan_proxy.dll cleanly!
exit /b 0
