# ExecutableLab - PE Internals

Educational C++ video series for the Practical Workflow Tools
YouTube channel.

## About This Public Repository

This is the public educational companion repository
for the ExecutableLab - PE Internals video series
on the Practical Workflow Tools YouTube channel.

It contains verified technical examples, source code,
build scripts, executable samples, technical evidence
and companion educational references.

Internal production manifests, narration batches,
storyboards, working video assets and private
development history are not included.

## Objectives

- Explain the Windows Portable Executable (PE) format.
- Compare PE32 and PE32+ executables.
- Explore executable headers and sections.
- Explain file offsets, RVAs and virtual addresses.
- Understand imports, exports and relocations.
- Develop a read-only C++ PE inspection utility.

## Episodes

| Episode | Topic | Status |
|---|---|---|
| [001](Episode_001/) | Anatomy of a Windows Executable | Published |
| [002](Episode_002/) | 32-bit vs. 64-bit Executables - PE32 and PE32+ | Scheduled |
| [003](Episode_003/) | PE Sections and Memory Layout | Master approved |
| 004 | Understanding VA, RVA and File Offsets | Planned |
| 005 | Imports, Exports and the Windows Loader | Planned |
| 006 | Building a C++ PE File Inspector | Planned |

## Episode 001 - Anatomy of a Windows Executable

Initial sample executables were compiled from identical
C++ source code using two compiler toolchains:

- Clang / LLD x86
- Clang / LLD x64
- Microsoft MSVC x86
- Microsoft MSVC x64

All four executables passed Windows runtime verification
with exit code 0 on December 15, 2026.

Each executable is 3072 bytes.

Microsoft compiler toolset: 14.52.37025.

Binary header comparison reports are included in the
Episode 001 starter directory.

## Episode 002 - PE32 and PE32+

Compare 32-bit and 64-bit Windows executables using
actual compiled C++ examples, disassembly and PE
header inspection.

- [Episode files](Episode_002/)
- [YouTube video](https://youtu.be/aWEe4dXb-sU)

Scheduled release: December 18, 2026, 8:00 AM EST.

## Episode 003 - PE Sections and Memory Layout

Explore how a 3,584-byte executable can define an
8,192-byte zero-initialized global buffer.

Topics include section headers, file and virtual
memory alignment, address conversion, Ghidra
inspection and base relocations.

- [Episode documentation](Episode_003/README.md)
- [Technical example](Episode_003/examples/)
- [Verified executable](Episode_003/captures/SectionLayout.exe)
- [Technical evidence](Episode_003/evidence/)

The portable build was verified successfully.
The original and rebuilt executables differ only
within verified timestamp fields.

## Free Companion Technical References

Printable references accompany selected episodes.

| Episode | Reference | PDF | Markdown |
|---|---|---|---|
| 001 | PE Header Quick Reference | [PDF](docs/references/PE-Header-Quick-Reference.pdf) | [Markdown](docs/references/PE-Header-Quick-Reference.md) |
| 003 | PE Sections and Memory Layout | [PDF](docs/references/PE-Sections-and-Memory-Layout-Quick-Reference.pdf) | [Markdown](docs/references/PE-Sections-and-Memory-Layout-Quick-Reference.md) |

## Production System

This series uses Video Production System V2
for enhanced technical video presentation, including
code visualization, technical diagrams, application
captures, narration and synchronized captions.

## Historical Evidence and Reproducibility

The repository preserves original captured executables
and technical reports from the series.

Selected historical compiler logs, header reports and
assembly listings have been sanitized to replace
machine-specific filesystem paths with neutral
placeholders:

- `[REPO_ROOT]`
- `[VS_INSTALL_ROOT]`

These changes preserve the recorded technical values.

Episode 001 includes portable MSVC build scripts for
both x86 and x64. Generated outputs are isolated in
Git-ignored `bin` directories so that original
technical evidence remains intact.

The updated Episode 001 builds passed architecture,
PE format, section count, entry point, file size and
runtime exit-code verification on December 16, 2026.

Historical narration drafts and storyboards are
planning records rather than final production evidence.

## Licensing

This repository uses mixed licensing:

- Original software examples: [MIT License](LICENSE).
- Companion educational references:
  [CC BY-NC 4.0](docs/references/LICENSE.md).
- Original video and production materials:
  all rights reserved, where applicable.
- Third-party material: respective applicable terms.

See [Copyright and Licensing Scope](COPYRIGHT.md)
for the exact scope of the license grants.

See [Third-Party Notices](THIRD-PARTY-NOTICES.md)
for additional information.

## Technical Reference

Microsoft Portable Executable format specification:

https://learn.microsoft.com/en-us/windows/win32/debug/pe-format

## Series Roadmap

See [SeriesRoadmap.md](SeriesRoadmap.md).

## Status

Last updated: December 16, 2026.

Episodes 001 and 002 have completed production.
Episode 003 master approved; publication preparation
is in progress.

Episode 004 is the next planned episode.
