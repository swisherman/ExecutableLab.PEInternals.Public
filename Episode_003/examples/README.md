# ExecutableLab Episode 003 - Technical Example

## Purpose

SectionLayout.cpp demonstrates executable code,
read-only data, initialized globals, zero-initialized
globals, initialized pointers and base relocations.

## Requirements

- Windows x64
- Microsoft Visual Studio or Visual Studio Build Tools
- Installed MSVC x86/x64 C++ tools

Verified environment:

- Visual Studio 2026 Community v18.12.2
- MSVC 14.52.37025

## Build

From PowerShell in this directory:

    .\Build-SectionLayout.cmd

The script uses vswhere.exe to locate Visual Studio.

It prefers MSVC 14.52.37025 when that toolset is
available in the selected installation. Otherwise,
it uses the default installed toolset.

Generated files are written to the bin directory.

The original reference executable in the captures
directory is not overwritten.

## Run

    .\bin\SectionLayout.exe
    $LASTEXITCODE

Expected exit code: 0.

The program does not produce console output.

## Original Reference Executable

File size: 3,584 bytes.

SHA-256:

    BC57793AFAD2BBCBC2E11BED56328D0639DFD50424AFCFC7DE9A72F2C1A2E484

See ../captures/SectionLayout.exe.

## Reproducibility Verification

The portable build was tested successfully.

The original and rebuilt executables matched across
all 11 compared PE header properties and all five
section layouts.

All non-timestamp bytes were identical.

Four differing bytes were identified exclusively
within the COFF and debug directory timestamps.

Different compiler or linker versions may produce
different executable layouts.

## Companion References

- [PDF](../../docs/references/PE-Sections-and-Memory-Layout-Quick-Reference.pdf)
- [Markdown](../../docs/references/PE-Sections-and-Memory-Layout-Quick-Reference.md)
