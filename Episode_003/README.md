# ExecutableLab Episode 003 - PE Sections and Memory Layout

Channel: Practical Workflow Tools

## Overview

This episode explores how Windows Portable Executable
files are organized on disk and represented in virtual memory.

A small C++ executable demonstrates how a 3,584-byte file
can contain an 8,192-byte zero-initialized global buffer.

## Learning Objectives

- Understand PE section headers.
- Explore .text, .rdata, .data, .pdata and .reloc.
- Distinguish file layout from virtual image layout.
- Understand FileAlignment and SectionAlignment.
- Convert between VA, RVA and file offsets.
- Understand zero-filled virtual memory.
- Explore section permissions and base relocations.
- Inspect a real executable using Ghidra and DUMPBIN.

## Technical Example

- [C++ source](examples/SectionLayout.cpp)
- [Build script](examples/Build-SectionLayout.cmd)
- [Build instructions](examples/README.md)
- [Original executable](captures/SectionLayout.exe)
- [Linker map](captures/SectionLayout.map)
- [PE headers](evidence/SectionLayout-Headers.txt)
- [Base relocations](evidence/SectionLayout-Relocations.txt)

## Verified Executable Properties

| Property | Value |
|---|---|
| Architecture | Windows x64 |
| Format | PE32+ |
| File size | 3,584 bytes |
| SizeOfImage | 32,768 bytes |
| FileAlignment | 0x200 |
| SectionAlignment | 0x1000 |
| Preferred image base | 0x140000000 |
| Entry point RVA | 0x1010 |
| Number of sections | 5 |
| Zero-initialized buffer | 8,192 bytes |
| Runtime exit code | 0 |

## Section Layout

All section values are hexadecimal.

| Section | RVA | Virtual size | Raw offset | Raw size |
|---|---:|---:|---:|---:|
| .text | 1000 | A5 | 400 | 200 |
| .rdata | 2000 | F4 | 600 | 200 |
| .data | 3000 | 2010 | 800 | 200 |
| .pdata | 6000 | C | A00 | 200 |
| .reloc | 7000 | C | C00 | 200 |

The .data section has a virtual size of 8,208 bytes
and a raw size of 512 bytes. Its zero-filled virtual
tail therefore contains 7,696 bytes.

SizeOfImage describes the virtual image extent,
not physical memory consumption or working-set size.

The preferred image base is not necessarily the
actual runtime load address because of ASLR.

## Companion Technical References

- [Printable PDF](../docs/references/PE-Sections-and-Memory-Layout-Quick-Reference.pdf)
- [Markdown reference](../docs/references/PE-Sections-and-Memory-Layout-Quick-Reference.md)

Both references include episode chapter timestamps.

## Build Reproducibility

The portable build script was verified using Visual
Studio 2026 Community and MSVC 14.52.37025.

The original and rebuilt executables have identical
section layouts and identical non-timestamp bytes.

Only four bytes differ, within the COFF and debug
directory timestamp fields.

Other compiler versions may produce different results.

## Technical Verification

The original executable was compiled using MSVC
14.52.37025 and passed Windows runtime verification
with exit code 0.

The portable rebuild matched all 11 compared PE
header properties and all five section layouts.

The recorded section properties describe the PE
image layout. Actual runtime page protections
and initial buffer contents were not independently
measured.

Additional technical evidence:

- [SectionLayout summary](evidence/SectionLayout-Summary.txt)
- [Episode 001 comparison headers](evidence/Episode001-x64-Headers.txt)
- [Episode 001 comparison summary](evidence/Episode001-x64-Summary.txt)

Chapter timestamps are included in the companion
PDF and Markdown references.

Machine-specific paths were removed from selected
technical evidence. Original evidence is preserved
in the private development workspace.

Internal production documentation and rendered
media assets are not included in this repository.

## Publication Status

Master video approved. YouTube publication pending.

## Further Reading

Microsoft PE Format specification:

https://learn.microsoft.com/en-us/windows/win32/debug/pe-format
