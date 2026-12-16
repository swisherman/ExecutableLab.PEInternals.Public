@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem ExecutableLab Episode 001 - x64 sample
rem Original captured evidence is preserved.
rem Generated files are written to the bin directory.

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"

if not exist "%VSWHERE%" (
    echo ERROR: Visual Studio Installer utility not found.
    exit /b 1
)

set "VSINSTALL="

for /f "usebackq delims=" %%I in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSINSTALL=%%I"

if not defined VSINSTALL (
    echo ERROR: Visual Studio with C++ tools not found.
    exit /b 1
)

set "VCVER="

if exist "%VSINSTALL%\VC\Tools\MSVC\14.52.37025\bin\Hostx64\x64\cl.exe" set "VCVER=-vcvars_ver=14.52.37025"

if not defined VCVER echo NOTE: Using the default installed MSVC toolset.

call "%VSINSTALL%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64 %VCVER%

if errorlevel 1 exit /b 1

pushd "%~dp0"
if errorlevel 1 exit /b 1

if not exist "bin" mkdir "bin"

if not exist "bin" goto :failed

where cl.exe
if errorlevel 1 goto :failed

where link.exe
if errorlevel 1 goto :failed

where dumpbin.exe
if errorlevel 1 goto :failed

cl.exe /nologo /c /O2 /GS- /Zl /GR- /Fo"bin\main.obj" "..\..\src\main.cpp"

if errorlevel 1 goto :failed

link.exe /NOLOGO /NODEFAULTLIB /ENTRY:entry /SUBSYSTEM:CONSOLE /MACHINE:X64 /OUT:"bin\ExecutableLab.exe" "bin\main.obj"

if errorlevel 1 goto :failed

dumpbin.exe /headers "bin\ExecutableLab.exe" > "bin\headers.txt"

if errorlevel 1 goto :failed

echo.
echo ExecutableLab x64 build completed successfully.
echo Generated files are in the bin directory.

popd
exit /b 0

:failed
echo ERROR: ExecutableLab x64 build failed.
popd
exit /b 1
