param(
    [string]$Source,
    [ValidateRange(0, 100)][int]$Quality = 80,
    [string]$Output,
    [switch]$EnsureOnly
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Get-CwebpPath {
    $cmd = Get-Command cwebp -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $skillRoot = Split-Path -Parent $PSScriptRoot
    $localBin = Join-Path $skillRoot 'bin\cwebp.exe'
    if (Test-Path -LiteralPath $localBin) { return $localBin }

    $repoBin = Join-Path (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $skillRoot))) 'Optimizer\bin\cwebp.exe'
    if (Test-Path -LiteralPath $repoBin) {
        New-Item -ItemType Directory -Path (Split-Path -Parent $localBin) -Force | Out-Null
        Copy-Item -LiteralPath $repoBin -Destination $localBin -Force
        return $localBin
    }

    # Auto-download official Windows x64 libwebp release from Google
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $baseUrl = 'https://storage.googleapis.com/downloads.webmproject.org/releases/webp/'
    $zipName = 'libwebp-1.6.0-windows-x64.zip'
    try {
        $html = (Invoke-WebRequest -Uri ($baseUrl + 'index.html') -UseBasicParsing -TimeoutSec 15).Content
        $matches = [regex]::Matches($html, 'libwebp-[0-9.]+-windows-x64\.zip')
        if ($matches.Count -gt 0) { $zipName = $matches[$matches.Count - 1].Value }
    } catch { }

    $tmpDir = Join-Path $env:TEMP ('libwebp_' + [guid]::NewGuid().ToString('N'))
    $zipPath = Join-Path $tmpDir $zipName
    New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
    try {
        Invoke-WebRequest -Uri ($baseUrl + $zipName) -OutFile $zipPath -UseBasicParsing -TimeoutSec 60
        Expand-Archive -LiteralPath $zipPath -DestinationPath $tmpDir -Force
        $exe = Get-ChildItem -LiteralPath $tmpDir -Filter 'cwebp.exe' -Recurse -File | Select-Object -First 1
        if (-not $exe) { throw 'cwebp.exe not found in downloaded archive.' }
        New-Item -ItemType Directory -Path (Split-Path -Parent $localBin) -Force | Out-Null
        Copy-Item -LiteralPath $exe.FullName -Destination $localBin -Force
        return $localBin
    } finally {
        Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

$cwebp = Get-CwebpPath
if ($EnsureOnly) {
    Write-Output "READY: $cwebp"
    exit 0
}

if (-not $Source -or -not (Test-Path -LiteralPath $Source -PathType Container)) {
    throw "Source folder not found: $Source"
}

$sourceFull = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $Source).Path)
$sourceTrim = $sourceFull.TrimEnd('\', '/')
$sourcePrefix = if ($sourceFull.EndsWith('\') -or $sourceFull.EndsWith('/')) { $sourceFull } else { $sourceFull + [IO.Path]::DirectorySeparatorChar }

if (-not $Output) { $Output = Join-Path $sourceFull 'optimized' }
$outFull = [IO.Path]::GetFullPath($Output).TrimEnd('\', '/')

$exts = @('.jpg', '.jpeg', '.png')
$files = Get-ChildItem -LiteralPath $sourceFull -Recurse -File | Where-Object {
    $dir = [IO.Path]::GetFullPath($_.DirectoryName).TrimEnd('\', '/')
    $inOutput = ($dir -eq $outFull) -or $dir.StartsWith($outFull + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)
    (-not $inOutput) -and ($exts -contains $_.Extension.ToLowerInvariant())
}

if (-not $files -or $files.Count -eq 0) {
    Write-Output "No JPG, JPEG, or PNG images found in: $sourceFull"
    exit 0
}

$converted = 0; $failed = 0; [long]$inBytes = 0; [long]$outBytes = 0

foreach ($f in $files) {
    $dirFull = [IO.Path]::GetFullPath($f.DirectoryName)
    $dirTrim = $dirFull.TrimEnd('\', '/')
    $relDir = if ($dirTrim -eq $sourceTrim) { '' } else { $dirFull.Substring($sourcePrefix.Length) }
    $targetDir = if ($relDir) { Join-Path $outFull $relDir } else { $outFull }
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null

    $outFile = Join-Path $targetDir ($f.BaseName + '.webp')
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & $cwebp -q $Quality -quiet $f.FullName -o $outFile 2>$null
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prevEap
    if ($code -eq 0 -and (Test-Path -LiteralPath $outFile)) {
        $converted++
        $inBytes += $f.Length
        $outBytes += (Get-Item -LiteralPath $outFile).Length
    } else {
        $failed++
        Write-Warning "Failed to convert: $($f.FullName)"
    }
}

$inMB = [math]::Round($inBytes / 1MB, 2)
$outMB = [math]::Round($outBytes / 1MB, 2)
$pct = if ($inBytes -gt 0) { [math]::Round((1 - ($outBytes / $inBytes)) * 100, 1) } else { 0 }

Write-Output "Converted: $converted | Failed: $failed"
Write-Output "Size: ${inMB} MB -> ${outMB} MB (${pct}% smaller)"
Write-Output "Output: $outFull"
if ($failed -gt 0) { exit 1 }
