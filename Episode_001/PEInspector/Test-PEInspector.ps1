param([string]$Starter = (Join-Path (Split-Path $PSScriptRoot -Parent) 'ExecutableLab-PE-Starter'))
$ErrorActionPreference = 'Stop'
$exe = Join-Path $PSScriptRoot 'bin\PEInspector.exe'
$rows = Get-Content -LiteralPath (Join-Path $Starter 'PE-Comparison.json') -Raw | ConvertFrom-Json
if ($rows.Count -ne 4) { throw 'Expected four reference records' }
$report = @()
foreach ($row in $rows) {
    $folder = if ($row.Compiler -eq 'Clang') { 'samples' } else { 'samples-msvc' }
    $sample = Join-Path $Starter "$folder\$($row.Architecture)\ExecutableLab.exe"
    $lines = & $exe $sample
    if ($LASTEXITCODE -ne 0) { throw "Inspector failed: $sample" }
    $actual = @{}
    foreach ($line in $lines) { if ($line -match '^([A-Za-z]+): (.*)$') { $actual[$Matches[1]] = $Matches[2] } }
    foreach ($prop in $row.PSObject.Properties) {
        if ($prop.Name -eq 'Compiler') { continue }
        if (-not $actual.ContainsKey($prop.Name) -or $actual[$prop.Name] -cne [string]$prop.Value) { throw "Mismatch $($row.Compiler) $($row.Architecture): $($prop.Name) expected $($prop.Value), got $($actual[$prop.Name])" }
    }
    $report += "PASS $($row.Compiler) $($row.Architecture) - all reference fields match"
    $report += $lines
}
$temp = Join-Path ([IO.Path]::GetTempPath()) ('PEInspector-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    $original = [IO.File]::ReadAllBytes((Join-Path $Starter 'samples\x86\ExecutableLab.exe'))
    $pe = [BitConverter]::ToInt32($original, 60)
    $cases = @(
        @{Name='short'; Bytes=[byte[]](0,1,2)},
        @{Name='bad-mz'; Offset=0; Value=0},
        @{Name='bad-pe-offset'; Offset=63; Value=255},
        @{Name='bad-pe-signature'; Offset=$pe; Value=0},
        @{Name='bad-magic'; Offset=($pe+24); Value=0},
        @{Name='short-optional-header'; Offset=($pe+20); Value=1},
        @{Name='truncated-file'; Bytes=[byte[]]$original[0..1023]}
    )
    foreach ($case in $cases) {
        if ($case.ContainsKey('Bytes')) { $bytes=$case.Bytes } else { $bytes=[byte[]]$original.Clone(); $bytes[$case.Offset]=$case.Value }
        $file=Join-Path $temp ($case.Name+'.bin')
        [IO.File]::WriteAllBytes($file,$bytes)
        # Redirect expected stderr through cmd to avoid PowerShell native-error handling differences.
        $message = & cmd.exe /d /c "`"$exe`" `"$file`" 2>&1"
        if ($LASTEXITCODE -ne 1) { throw "Expected rejection: $($case.Name)" }
        $report += "PASS rejected $($case.Name): $message"
    }
} finally { Remove-Item -LiteralPath $temp -Recurse -Force }
$report += 'All 11 cases passed.'
$report | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'verification.txt') -Encoding UTF8
$report | Write-Output
