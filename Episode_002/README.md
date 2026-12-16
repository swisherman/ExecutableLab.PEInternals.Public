# ExecutableLab Episode 002 - PE32 and PE32+

## 32-bit vs. 64-bit Executables

This episode compares Windows x86 and x64 executables
compiled from the same C++ source using Clang/LLD
and Microsoft MSVC.

## Learning Objectives

- Distinguish machine type from executable format.
- Compare PE32 and PE32+ optional headers.
- Understand differences in pointer size.
- Compare x86 and x64 argument passing.
- Inspect compiler-generated assembly and executable headers.
- Interpret address-related fields according to their
  documented layout rather than assuming their widths.

## Technical Examples

- [C++ sample](examples/architecture.cpp)
- [MSVC build script](examples/build-msvc.cmd)
- [Python PE reader](examples/inspect_pe.py)
- [Technical captures](captures/)
- [Comparison evidence](evidence/)
- [Runtime verification](captures/runtime-verification.txt)

The Python reader is a teaching example, not a
general-purpose hardened PE parser.

## Verification

The Clang/LLD and MSVC samples were inspected and
verified. All four recorded runtime tests passed.

The public technical evidence includes compiler
output, executable headers, assembly listings,
comparison reports and runtime verification results.

- [MSVC comparison report](captures/msvc-comparison.txt)
- [Runtime verification results](captures/runtime-verification.txt)
- [Clang/LLD header comparison](evidence/header-comparison.txt)

## Video Production

Production was completed on December 15, 2026.

The episode uses actual compiled examples and
verified technical demonstrations.

Internal production manifests, narration scripts,
storyboards and production checkpoints are maintained
separately from this public educational repository.

## YouTube Publication

Title: C++ ExecutableLab Episode 002: 32-bit vs.
64-bit Executables | PE32 and PE32+

Scheduled release: December 18, 2026, 8:00 AM EST.

[Watch Episode 002 on YouTube](https://youtu.be/aWEe4dXb-sU)

## Technical Reference

[Microsoft PE format specification](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format)
