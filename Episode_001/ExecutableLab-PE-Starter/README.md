# ExecutableLab - PE Internals Starter

Companion technical examples for Episode 001:
Anatomy of a Windows Executable.

## Verified Executables

Identical C++ source was compiled for Windows x86 and x64
using Clang/LLD and Microsoft MSVC.

| Toolchain | Architecture | File | Runtime |
|---|---|---|---|
| Clang/LLD | x86 | `samples/x86/ExecutableLab.exe` | PASS |
| Clang/LLD | x64 | `samples/x64/ExecutableLab.exe` | PASS |
| MSVC | x86 | `samples-msvc/x86/ExecutableLab.exe` | PASS |
| MSVC | x64 | `samples-msvc/x64/ExecutableLab.exe` | PASS |

All four original executables are 3072 bytes and passed
Windows runtime verification with exit code 0.

These minimal console executables print nothing and
have no imported DLLs.

## Rebuild with Microsoft Visual C++

Install Visual Studio or Visual Studio Build Tools
with the C++ x86/x64 build tools.

From this starter directory, run:

```powershell
.\samples-msvc\x64\build.cmd
.\samples-msvc\x86\build.cmd
```

The scripts locate Visual Studio using `vswhere`,
prefer MSVC 14.52.37025 when available, and otherwise
use the default installed MSVC toolset.

Generated executables, object files and PE header
reports are written into separate directories:

- `samples-msvc/x64/bin/`
- `samples-msvc/x86/bin/`

These directories are excluded from Git.

The original captured executables and reports are
not overwritten.

## Portable Build Verification

The updated scripts were verified on December 16, 2026,
using MSVC 14.52.37025.

Both generated executables:

- Compiled and linked successfully.
- Had the expected machine identifiers and PE formats.
- Contained four PE sections.
- Had an entry point RVA of `0x1000`.
- Measured 3072 bytes.
- Returned exit code 0.

The regenerated files are not byte-identical to the
original captures. The inspected PE properties and
runtime exit codes matched.

## Inspect the Original Samples

From a Visual Studio Developer Command Prompt:

```cmd
dumpbin /headers samples\x86\ExecutableLab.exe
dumpbin /headers samples\x64\ExecutableLab.exe
dumpbin /headers samples-msvc\x86\ExecutableLab.exe
dumpbin /headers samples-msvc\x64\ExecutableLab.exe
```

Compare MZ, e_lfanew, the PE signature, Machine,
optional header Magic, ImageBase and section headers.

The original Clang/LLD captures were generated with
GNU objdump. The MSVC captures use Microsoft DUMPBIN.

Historical machine-specific paths in selected reports
have been replaced with neutral placeholders.
Technical values have been preserved.

## References

- [Microsoft PE format specification](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format)
- [PE Header Quick Reference (PDF)](../../docs/references/PE-Header-Quick-Reference.pdf)
- [PE Header Quick Reference (Markdown)](../../docs/references/PE-Header-Quick-Reference.md)
