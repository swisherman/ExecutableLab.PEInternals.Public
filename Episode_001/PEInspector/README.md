# Episode 001 - PEInspector
Read-only educational C++17 command-line parser. Place this directory alongside ExecutableLab-PE-Starter under Episode_001. From an x64 Visual Studio developer environment run Build.cmd, then run Test-PEInspector.ps1 in PowerShell. The test compares all fields in PE-Comparison.json (except compiler, which is provenance rather than a parsed field) and rejects seven corrupted or truncated copies. Original samples are never changed. Exit codes: 0 inspected, 1 rejected or I/O error, 2 incorrect usage.

Scope: DOS/PE signatures, COFF machine and section count, optional header fields, section table and raw data bounds. This is not a complete Windows loader validator; no import parsing, execution or modification. Educational file size limit: 64 MiB. Narrow command-line paths are used in this version.

Reference: https://learn.microsoft.com/en-us/windows/win32/debug/pe-format
