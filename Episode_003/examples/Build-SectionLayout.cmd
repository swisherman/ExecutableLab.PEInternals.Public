@echo off
setlocal EnableExtensions

rem ExecutableLab Episode 003
rem Discover Visual Studio and configure the x64 compiler.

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

echo Visual Studio: %VSINSTALL%

set "VCVER="

if exist "%VSINSTALL%\VC\Tools\MSVC\14.52.37025\bin\Hostx64\x64\cl.exe" set "VCVER=-vcvars_ver=14.52.37025"

if not defined VCVER echo NOTE: Using the default installed MSVC toolset.

call "%VSINSTALL%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64 %VCVER%

if errorlevel 1 exit /b 1

cd /d "%~dp0"

if not exist "bin" mkdir "bin"

cl.exe /nologo /c /Od /GS- /Zl /W4 /Fo"bin\SectionLayout.obj" SectionLayout.cpp

if errorlevel 1 exit /b 1

link.exe /nologo /MACHINE:X64 /ENTRY:entry /SUBSYSTEM:CONSOLE /NODEFAULTLIB /DYNAMICBASE /NXCOMPAT /FIXED:NO /INCREMENTAL:NO /OPT:NOREF /OUT:"bin\SectionLayout.exe" /MAP:"bin\SectionLayout.map" "bin\SectionLayout.obj"

if errorlevel 1 exit /b 1

echo.
echo SectionLayout build completed successfully.

exit /b 0
