---
name: bulk-webp-optimizer
description: >-
  Bulk-optimize JPG, JPEG, and PNG images to WebP (-q 80) while preserving the
  exact subfolder structure inside an `optimized` subfolder. Also supports
  checking status, help, and viewing or changing output settings (quality,
  output folder, lossless, width). Use whenever the user asks to optimize,
  compress, shrink, or convert a folder of images to WebP, or manage bulk-webp
  setup, status, help, or settings.
---

# Bulk WebP Optimizer

Convert `.jpg`, `.jpeg`, and `.png` images in a folder (and all subfolders) to `.webp`, mirroring the original directory tree inside `<SourceFolder>\optimized` (or a custom output folder).

## Rules for Non-Technical Users

- **Never** ask the user to install software, edit `PATH`, download binaries, or run terminal commands.
- **Only** ask for what is missing — usually just: *"Which folder of images would you like me to optimize?"*
- Originals are never modified or deleted.

## Commands (Run via `scripts/optimize.ps1`)

Let `OPT` = `<this-skill-dir>/scripts/optimize.ps1` (run with `powershell -ExecutionPolicy Bypass -File "<OPT>" ...`):

- **Optimize a folder** (default `Quality=80`, `Output=<Source>\optimized`):
  `... -Source "<SourceFolder>" [-Output "<OutFolder>"] [-Quality 0..100] [-Lossless] [-Width <px>]`
- **Check status** (install path, `cwebp` version, active settings):
  `... -Status`
- **Show help**:
  `... -Help`
- **View saved settings**:
  `... -Config`
- **Change & save default settings**:
  `... -SaveConfig [-Quality 0..100] [-Output "<OutFolder>"] [-Lossless:$true|$false] [-Width <px>]`
- **Reset settings to defaults**:
  `... -ResetConfig`
- **Setup / repair `cwebp.exe`**:
  Run `setup.ps1 [-Scope Global|Workspace]` from the repo, or `... -EnsureOnly`.

## macOS / Linux Fallback

Ensure `cwebp` is available (`brew install webp` / `apt-get install -y webp`, or fetch `libwebp` from `https://storage.googleapis.com/downloads.webmproject.org/releases/webp/`), then convert `.jpg`, `.jpeg`, and `.png` recursively into `<SourceFolder>/optimized/` (skipping `optimized/`) with `cwebp -q 80`.

## Output Summary

After converting, report in plain English:
- Images converted (and any failures, if > 0)
- Total size before -> after and `%` smaller
- Exact output folder path
