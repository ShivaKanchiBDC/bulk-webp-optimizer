param(
    [string]$Source,
    [ValidateRange(0, 100)][int]$Quality = -1,
    [string]$Output,
    [switch]$Lossless,
    [ValidateRange(0, 10000)][int]$Width = -1,
    [switch]$EnsureOnly,
    [switch]$Status,
    [switch]$Config,
    [switch]$SaveConfig,
    [switch]$ResetConfig,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$skillRoot = Split-Path -Parent $PSScriptRoot
$localBin = Join-Path $skillRoot 'bin\cwebp.exe'
$configPath = Join-Path $skillRoot 'config.json'

function Find-CwebpPath {
    $cmd = Get-Command cwebp -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    if (Test-Path -LiteralPath $localBin) { return $localBin }
    $repoBin = Join-Path (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $skillRoot))) 'Optimizer\bin\cwebp.exe'
    if (Test-Path -LiteralPath $repoBin) { return $repoBin }
    return $null
}

function Get-CwebpPath {
    $found = Find-CwebpPath
    if ($found) {
        if ($found -ne $localBin -and -not (Get-Command cwebp -ErrorAction SilentlyContinue)) {
            New-Item -ItemType Directory -Path (Split-Path -Parent $localBin) -Force | Out-Null
            Copy-Item -LiteralPath $found -Destination $localBin -Force
            return $localBin
        }
        return $found
    }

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

function Get-EffectiveConfig {
    $cfg = [ordered]@{ quality = 80; lossless = $false; width = 0; output = '' }
    if (Test-Path -LiteralPath $configPath) {
        $saved = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
        if ($null -ne $saved.quality) { $cfg.quality = [int]$saved.quality }
        if ($null -ne $saved.lossless) { $cfg.lossless = [bool]$saved.lossless }
        if ($null -ne $saved.width) { $cfg.width = [int]$saved.width }
        if ($null -ne $saved.output) { $cfg.output = [string]$saved.output }
    }
    return $cfg
}

function Show-Config($cfg) {
    $outDesc = if ($cfg.output) { $cfg.output } else { '<Source>\optimized (default)' }
    $widthDesc = if ($cfg.width -gt 0) { "$($cfg.width) px" } else { 'original' }
    $srcLabel = if (Test-Path -LiteralPath $configPath) { $configPath } else { 'built-in defaults' }
    Write-Output "Config ($srcLabel):"
    Write-Output "  Quality : $($cfg.quality)"
    Write-Output "  Lossless: $($cfg.lossless)"
    Write-Output "  Width   : $widthDesc"
    Write-Output "  Output  : $outDesc"
}

if ($Help) {
    Write-Output @"
Bulk WebP Optimizer - Commands & Options
  Convert : optimize.ps1 -Source <folder> [-Output <folder>] [-Quality 0..100] [-Lossless] [-Width <px>]
  Status  : optimize.ps1 -Status
  Config  : optimize.ps1 -Config
  Save    : optimize.ps1 -SaveConfig [-Quality 0..100] [-Output <folder>] [-Lossless:`$true|`$false] [-Width <px>]
  Reset   : optimize.ps1 -ResetConfig
  Setup   : setup.ps1 [-Scope Global|Workspace]   |   optimize.ps1 -EnsureOnly
"@
    exit 0
}

if ($ResetConfig) {
    if (Test-Path -LiteralPath $configPath) { Remove-Item -LiteralPath $configPath -Force }
    Write-Output 'Configuration reset to defaults.'
    Show-Config (Get-EffectiveConfig)
    exit 0
}

if ($SaveConfig) {
    $cfg = Get-EffectiveConfig
    if ($Quality -ge 0) { $cfg.quality = $Quality }
    if ($PSBoundParameters.ContainsKey('Lossless')) { $cfg.lossless = [bool]$Lossless }
    if ($Width -ge 0) { $cfg.width = $Width }
    if ($PSBoundParameters.ContainsKey('Output')) { $cfg.output = $Output }
    $cfg | ConvertTo-Json | Set-Content -LiteralPath $configPath -Encoding UTF8
    Write-Output 'Configuration saved.'
    Show-Config $cfg
    exit 0
}

if ($Config) {
    Show-Config (Get-EffectiveConfig)
    exit 0
}

if ($Status) {
    $globalDir = Join-Path $env:USERPROFILE '.agents\skills\bulk-webp-optimizer'
    $found = Find-CwebpPath
    $cwebpStatus = if ($found) {
        $prevEap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        $ver = (& $found -version 2>$null | Select-Object -First 1)
        $ErrorActionPreference = $prevEap
        "Ready ($found, v$ver)"
    } else {
        'Not installed yet (auto-downloads on setup or first run)'
    }
    Write-Output "Skill Path    : $skillRoot"
    Write-Output "Global Install: $(Test-Path -LiteralPath $globalDir) ($globalDir)"
    Write-Output "cwebp Binary  : $cwebpStatus"
    Show-Config (Get-EffectiveConfig)
    exit 0
}

$cwebp = Get-CwebpPath
if ($EnsureOnly) {
    Write-Output "READY: $cwebp"
    exit 0
}

if (-not $Source -or -not (Test-Path -LiteralPath $Source -PathType Container)) {
    throw "Source folder not found: $Source"
}

$cfg = Get-EffectiveConfig
$effQuality = if ($Quality -ge 0) { $Quality } else { $cfg.quality }
$effLossless = if ($PSBoundParameters.ContainsKey('Lossless')) { [bool]$Lossless } else { $cfg.lossless }
$effWidth = if ($Width -ge 0) { $Width } else { $cfg.width }
$effOutput = if ($PSBoundParameters.ContainsKey('Output')) { $Output } else { $cfg.output }

$sourceFull = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $Source).Path)
$sourceTrim = $sourceFull.TrimEnd('\', '/')
$sourcePrefix = if ($sourceFull.EndsWith('\') -or $sourceFull.EndsWith('/')) { $sourceFull } else { $sourceFull + [IO.Path]::DirectorySeparatorChar }

if (-not $effOutput) { $effOutput = Join-Path $sourceFull 'optimized' }
$outFull = [IO.Path]::GetFullPath($effOutput).TrimEnd('\', '/')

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
    $cwebpArgs = @('-q', $effQuality, '-quiet')
    if ($effLossless) { $cwebpArgs += '-lossless' }
    if ($effWidth -gt 0) { $cwebpArgs += @('-resize', $effWidth, 0) }
    $cwebpArgs += @($f.FullName, '-o', $outFile)

    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & $cwebp @cwebpArgs 2>$null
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
