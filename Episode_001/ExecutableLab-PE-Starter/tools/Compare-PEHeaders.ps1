param(
    [string]$Root = (Split-Path $PSScriptRoot -Parent)
)

$ErrorActionPreference = "Stop"

function Read-PEHeaders {
    param(
        [string]$Path,
        [string]$Compiler,
        [string]$Architecture
    )

    $b = [System.IO.File]::ReadAllBytes($Path)

    if ($b.Length -lt 64) {
        throw "File too small: $Path"
    }

    if ([BitConverter]::ToUInt16($b, 0) -ne 0x5A4D) {
        throw "Invalid DOS signature: $Path"
    }

    $pe = [BitConverter]::ToInt32($b, 0x3C)

    if ($pe -lt 64 -or $pe -gt ($b.Length - 24)) {
        throw "Invalid PE offset: $Path"
    }

    if ([BitConverter]::ToUInt32($b, $pe) -ne 0x4550) {
        throw "Invalid PE signature: $Path"
    }

    $coff = $pe + 4
    $optional = $coff + 20

    $machine = [BitConverter]::ToUInt16($b, $coff)
    $sections = [BitConverter]::ToUInt16($b, $coff + 2)
    $optionalSize = [BitConverter]::ToUInt16($b, $coff + 16)

    if ($optionalSize -lt 2 -or
        ($optional + $optionalSize) -gt $b.Length) {
        throw "Invalid optional header size: $Path"
    }

    $magic = [BitConverter]::ToUInt16($b, $optional)

    switch ($magic) {
        0x10B {
            $format = "PE32"
            $minimumSize = 96
        }
        0x20B {
            $format = "PE32+"
            $minimumSize = 112
        }
        default {
            throw "Unsupported PE format: $Path"
        }
    }

    if ($optionalSize -lt $minimumSize) {
        throw "Truncated optional header: $Path"
    }

    if ($magic -eq 0x10B) {
        $imageBase = [BitConverter]::ToUInt32(
            $b, $optional + 28
        )
        $baseOfData = "0x{0:X}" -f (
            [BitConverter]::ToUInt32($b, $optional + 24)
        )
    }
    else {
        $imageBase = [BitConverter]::ToUInt64(
            $b, $optional + 24
        )
        $baseOfData = "Not present"
    }

    $entryPoint = [BitConverter]::ToUInt32($b, $optional + 16)
    $sectionAlignment = [BitConverter]::ToUInt32($b, $optional + 32)
    $fileAlignment = [BitConverter]::ToUInt32($b, $optional + 36)
    $sizeOfImage = [BitConverter]::ToUInt32($b, $optional + 56)
    $sizeOfHeaders = [BitConverter]::ToUInt32($b, $optional + 60)

    $sectionTable = $optional + $optionalSize

    if (($sectionTable + 40 * $sections) -gt $b.Length) {
        throw "Truncated section table: $Path"
    }

    $sectionNames = for ($i = 0; $i -lt $sections; $i++) {
        $offset = $sectionTable + ($i * 40)

        [System.Text.Encoding]::ASCII.GetString(
            $b, $offset, 8
        ).TrimEnd([char]0)
    }

    [PSCustomObject]@{
        Compiler             = $Compiler
        Architecture         = $Architecture
        Format               = $format
        FileSize             = $b.Length
        DOSSignature         = "MZ"
        PEOffset             = "0x{0:X}" -f $pe
        PESignature          = "50 45 00 00"
        Machine              = "0x{0:X4}" -f $machine
        Magic                = "0x{0:X4}" -f $magic
        NumberOfSections     = $sections
        OptionalHeaderSize   = $optionalSize
        OptionalHeaderOffset = "0x{0:X}" -f $optional
        SectionTableOffset   = "0x{0:X}" -f $sectionTable
        ImageBase            = "0x{0:X}" -f $imageBase
        BaseOfData           = $baseOfData
        EntryPointRVA        = "0x{0:X}" -f $entryPoint
        SectionAlignment     = $sectionAlignment
        FileAlignment        = $fileAlignment
        SizeOfImage          = $sizeOfImage
        SizeOfHeaders        = $sizeOfHeaders
        Sections             = $sectionNames -join ", "
    }
}

$results = foreach ($compiler in @("Clang", "MSVC")) {
    $folder = if ($compiler -eq "Clang") {
        "samples"
    } else {
        "samples-msvc"
    }

    foreach ($arch in @("x86", "x64")) {
        $exe = Join-Path $Root "$folder\$arch\ExecutableLab.exe"

        Read-PEHeaders `
            -Path $exe `
            -Compiler $compiler `
            -Architecture $arch
    }
}

$results | Format-List

$results | Export-Csv `
    -Path (Join-Path $Root "PE-Comparison.csv") `
    -NoTypeInformation

$results | ConvertTo-Json -Depth 4 |
    Set-Content `
        -Path (Join-Path $Root "PE-Comparison.json") `
        -Encoding UTF8

$results | Format-List |
    Out-File `
        -FilePath (Join-Path $Root "PE-Comparison.txt") `
        -Encoding UTF8

Write-Host "`nPE comparison reports generated."
