# PE Sections and Memory Layout

**Practical Workflow Tools | ExecutableLab / PE Internals | Episode 003**  
Quick reference • Final publication edition • Master Revision 03 (13:17)

## 1. The real executable — 00:00

`SectionLayout.exe` is a PE32+ x64 example built with MSVC 14.52.37025. Its 3,584-byte file describes a 32,768-byte virtual image containing an 8,192-byte global array. Image extent is not physical RAM consumption.

| Header property | Hex | Decimal bytes |
|---|---:|---:|
| File size | 0xE00 | 3,584 |
| SizeOfHeaders | 0x400 | 1,024 |
| SizeOfImage | 0x8000 | 32,768 |
| FileAlignment | 0x200 | 512 |
| SectionAlignment | 0x1000 | 4,096 |

Preferred image base: `0x140000000`. Entry RVA: `0x1010`.

## 2. Actual section table — 03:16

All numeric entries below are hexadecimal. Each section header occupies 40 bytes.

| Section | RVA | Virtual size | Raw offset | Raw size | Access |
|---|---:|---:|---:|---:|---|
| .text | 0x1000 | 0xA5 | 0x400 | 0x200 | R-X |
| .rdata | 0x2000 | 0xF4 | 0x600 | 0x200 | R-- |
| .data | 0x3000 | 0x2010 | 0x800 | 0x200 | RW- |
| .pdata | 0x6000 | 0xC | 0xA00 | 0x200 | R-- |
| .reloc | 0x7000 | 0xC | 0xC00 | 0x200 | R-- |

`.text`: code; `.rdata`: constant data and metadata; `.data`: writable globals; `.pdata`: x64 runtime function table; `.reloc`: base relocations (discardable). Names are conventions; inspect actual flags and directories.

## 3. Section header fields and alignment

**Video:** 02:24 section headers; 04:17 file vs. virtual layout; 05:08 file alignment; 06:01 section alignment.

| Field | Meaning |
|---|---|
| VirtualAddress | Starting RVA |
| VirtualSize | Declared virtual extent before alignment |
| PointerToRawData | Starting file offset |
| SizeOfRawData | Stored extent, including file padding |
| Characteristics | Content and access flags |

File layout: `0x400 + 5 × 0x200 = 0xE00`. The `.text` raw size exceeds its virtual size by 347 bytes. For this sample, round `.data` virtual size up to SectionAlignment: `0x2010 → 0x3000`; next section starts at `0x3000 + 0x3000 = 0x6000`.

## 4. Address conversion: check bounds first — 06:52

- `VA = actual image base + RVA`; use the preferred base for preferred VA only.
- `d = RVA - section.VirtualAddress`.
- For a byte within the declared virtual extent **and** stored raw extent (`0 <= d < VirtualSize` and `d < SizeOfRawData`), `file offset = PointerToRawData + d`. Also check actual file length. This conservative rule is for section content in this sample, not a universal parser for headers, padding or malformed images.

**Entry point:** `0x140000000 + 0x1010 = 0x140001010`. In `.text`, `d = 0x1010 - 0x1000 = 0x10`; file offset `0x400 + 0x10 = 0x410`.

| Item | RVA | Raw offset | Stored value |
|---|---:|---:|---|
| readOnlyMessage | 0x2000 | 0x600 | ExecutableLab - Section Layout |
| initializedValue | 0x3000 | 0x800 | 40 |
| messagePointer | 0x3008 | 0x808 | 0x140002000 |

Little-endian bytes (in increasing address order; video 09:31):

- Integer: `28 00 00 00` = `0x00000028` = 40.
- Pointer: `00 20 00 40 01 00 00 00` = `0x0000000140002000`.

## 5. Why the array is bigger than the file — 10:23

The linker combines an 8,192-byte `.bss` contribution with `.data`; no separate `.bss` section exists in this executable. The first 16 bytes precede the array.

```text
.data virtual extent (RVA, half-open intervals)
0x3000        0x3010       0x3200                 0x5010
| 16 bytes    | 496 bytes  | 7,696 zero-filled bytes |
|<------ 512 raw bytes --->|                         |
              |<--------- 8,192-byte array ---------->|
|<--------------- 8,208-byte VirtualSize ------------>|
```

Schematic, not to scale. Raw-backed range: `[0x3000, 0x3200)`; zero-filled tail: `[0x3200, 0x5010)`. Aligned section interval ends at `0x6000`, not `0x5010`.

`0x2010 - 0x200 = 0x1E10 = 7,696 bytes`. At RVA `0x4000`, displacement `0x1000` is inside the virtual extent but outside the raw extent. There is **no corresponding raw section byte**. Ghidra displays zeros in its static model; pre-entry runtime contents were not directly measured.

## 6. Permissions and relocation — 11:22

R = read, W = write, X = execute. Access columns in the table are declared PE characteristics, not measured runtime page protections. The Ghidra `tdb` artificial block is not an original PE section.

The DIR64 relocation has block RVA `0x3000` and entry offset `0x8`, identifying the pointer at RVA `0x3008`. If the image is rebased, the loader can adjust the stored 64-bit pointer by the difference between actual and preferred image bases. The pointer's RVA stays the same.

## 7. Reproduce and verify

**Video:** 00:44 C++ example; 01:32 build; 07:51 Ghidra Memory Map; 08:43 Listing.

From a Visual Studio developer command prompt in the sample executable directory:

```text
dumpbin /headers SectionLayout.exe
dumpbin /relocations SectionLayout.exe
```

Use the linker map to locate the globals and functions; import the same executable into Ghidra and compare its Memory Map and Listing. Check the file independently with a binary reader. The sample passed 10/10 independent checks and returned exit code 0. This does not establish all runtime memory properties.

SHA-256 of the inspected executable:

```text
BC57793AFAD2BBCBC2E11BED56328D0639
DFD50424AFCFC7DE9A72F2C1A2E484
```

Join the two lines without whitespace to compare the hash. Rebuilds may differ.

## References — episode recap at 12:21

- [Microsoft PE Format specification](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format)
- [Microsoft IMAGE_SECTION_HEADER documentation](https://learn.microsoft.com/en-us/windows/win32/api/winnt/ns-winnt-image_section_header)

Episode evidence: SectionLayout linker map, DUMPBIN headers and relocations, independent PowerShell byte inspection, and Ghidra static analysis. Reviewed against the Episode 003 narration and Revision 03 visual package. Chapter timestamps are from the approved Revision 03 master. Public video and repository links are not yet published.
