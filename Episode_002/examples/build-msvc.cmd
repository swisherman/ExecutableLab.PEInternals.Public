@echo off
setlocal
if not defined VSCMD_ARG_TGT_ARCH (echo Run in an x86 or x64 Native Tools Command Prompt.& exit /b 1)
if /i not "%VSCMD_ARG_TGT_ARCH%"=="x86" if /i not "%VSCMD_ARG_TGT_ARCH%"=="x64" exit /b 1
pushd "%~dp0"
if not exist ..\captures mkdir ..\captures
set "OUT=..\captures\msvc-%VSCMD_ARG_TGT_ARCH%"
cl /nologo /c /O1 /GS- /Fo"%OUT%.obj" /Fa"%OUT%.asm" /FAs architecture.cpp || exit /b 1
link /nologo /entry:entry /subsystem:console /nodefaultlib /out:"%OUT%.exe" "%OUT%.obj" || exit /b 1
dumpbin /headers "%OUT%.exe" > "%OUT%-headers.txt" || exit /b 1
dumpbin /disasm "%OUT%.exe" > "%OUT%-disasm.txt" || exit /b 1
popd
