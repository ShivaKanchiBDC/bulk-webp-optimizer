param(
    [ValidateSet('Global', 'Workspace')][string]$Scope = 'Global'
)

$ErrorActionPreference = 'Stop'

$sourceSkill = Join-Path $PSScriptRoot '.agents\skills\bulk-webp-optimizer'
if (-not (Test-Path -LiteralPath $sourceSkill -PathType Container)) {
    throw "Skill folder not found at: $sourceSkill"
}

if ($Scope -eq 'Global') {
    $targetSkill = Join-Path $env:USERPROFILE '.agents\skills\bulk-webp-optimizer'
    New-Item -ItemType Directory -Path (Split-Path -Parent $targetSkill) -Force | Out-Null
    Copy-Item -LiteralPath $sourceSkill -Destination (Split-Path -Parent $targetSkill) -Recurse -Force
} else {
    $targetSkill = $sourceSkill
}

$localOptimizerBin = Join-Path $PSScriptRoot 'Optimizer\bin\cwebp.exe'
$targetBin = Join-Path $targetSkill 'bin\cwebp.exe'
if ((Test-Path -LiteralPath $localOptimizerBin) -and -not (Test-Path -LiteralPath $targetBin)) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $targetBin) -Force | Out-Null
    Copy-Item -LiteralPath $localOptimizerBin -Destination $targetBin -Force
}

$optimizeScript = Join-Path $targetSkill 'scripts\optimize.ps1'
& powershell -ExecutionPolicy Bypass -File $optimizeScript -EnsureOnly

Write-Output "Installed ($Scope): $targetSkill"
