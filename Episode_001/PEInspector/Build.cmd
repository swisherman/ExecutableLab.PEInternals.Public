@echo off
setlocal
cd /d "%~dp0"
if not exist bin mkdir bin
if not defined VCToolsInstallDir (
    echo Run from a Visual Studio x64 Native Tools Command Prompt.
    exit /b 1
)
cl /nologo /std:c++17 /EHsc /W4 /O2 /Fo"bin\main.obj" /Fe"bin\PEInspector.exe" main.cpp
exit /b %errorlevel%
