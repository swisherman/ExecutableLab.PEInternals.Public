# Windows PE Header — Quick Reference

**Practical Workflow Tools | ExecutableLab — PE Internals | Episode 001**  
Companion to Scene 5 (03:28): Anatomy of the PE Header

## 1. Read the file from top to bottom

```text
File offset 0x00  DOS header (MZ)
            0x3C  e_lfanew ───────────┐
                  DOS stub / padding  │
                                      ▼
       e_lfanew   PE signature (4 bytes)
                  COFF header (20 bytes)
                  Optional header (variable size)
                  Section table (40 bytes per entry)
                  Section data (at recorded file offsets)
```

The section table is located at `e_lfanew + 4 + 20 + SizeOfOptionalHeader`. The Optional Header is required for PE images despite its name. Layout is schematic; gaps and other data may exist.

## 2. Essential fields

| Header | Field | Meaning |
|---|---|---|
| DOS | `e_magic` | MZ marker |
| DOS | `e_lfanew` | File offset of PE signature |
| COFF | `Machine` | Target CPU |
| COFF | `NumberOfSections` | Section table entry count |
| COFF | `SizeOfOptionalHeader` | Optional header byte length |
| COFF | `Characteristics` | Image attribute flags |
| Optional | `Magic` | PE32 or PE32+ layout |
| Optional | `AddressOfEntryPoint` | Entry point RVA (zero if absent) |
| Optional | `ImageBase` | Preferred load base |
| Optional | `SectionAlignment` | Memory alignment |
| Optional | `FileAlignment` | Disk alignment |
| Optional | `SizeOfImage` | Image extent in memory |
| Optional | `SizeOfHeaders` | Aligned header extent on disk |
| Optional | Data directories | Locations and sizes of structures such as imports |
| Section | `VirtualAddress`, `VirtualSize` | Section RVA and memory size |
| Section | `PointerToRawData`, `SizeOfRawData` | Disk location and stored size |
| Section | `Characteristics` | Section flags, including R/W/X |

## 3. Recognize these values

| Value | Meaning |
|---|---|
| `4D 5A` | MZ bytes (integer `0x5A4D`) |
| `50 45 00 00` | PE signature bytes (integer `0x00004550`) |
| `0x014C` / `0x8664` | x86 / x64 machine |
| `0x010B` / `0x020B` | PE32 / PE32+ magic |

Typical sections: `.text` code; `.rdata` read-only data; `.data` writable initialized data; `.rsrc` resources; `.reloc` base relocations. Names are conventions, not guarantees.

## 4. Disk versus memory: worked example

Assume a section starts at RVA `0x1000`, with raw data at file offset `0x400` and raw size `0x600`. Actual load base is `0x140000000`. Find the byte at RVA `0x1120`:

- Section-relative displacement: `0x1120 - 0x1000 = 0x120`
- File offset: `0x400 + 0x120 = 0x520`
- Virtual address: `0x140000000 + 0x1120 = 0x140001120`

**RVA is relative to the loaded image; file offset is relative to the file on disk.** For a section RVA, add the section-relative displacement to `PointerToRawData` only if it maps to valid stored bytes. Zero-filled memory may have no corresponding file bytes. Use the actual load base for runtime VA, not necessarily `ImageBase`.

## Reference

[Microsoft Learn — PE Format](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format). This is a simplified educational reference for Windows PE images, not a complete parser specification. Example addresses are illustrative, not captured from Episode 001.
