---
name: bulk-webp-optimizer
description: >-
  Bulk-optimize JPG, JPEG, and PNG images to WebP (-q 90) while preserving the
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
- **Always estimate & ask before optimizing**: before converting any images, run `-Estimate` first, show the user how many images were found, current size vs. estimated optimized size (`%` saved), and the output folder, then wait for confirmation before converting.
- Originals are never modified or deleted.

## Workflow (Optimize a Folder)

Let `OPT` = `<this-skill-dir>/scripts/optimize.ps1` (run with `powershell -ExecutionPolicy Bypass -File "<OPT>" ...`):

1. **Get folder**: If missing, ask the user for the folder path in plain English.
2. **Preview & estimate (no files written)**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<OPT>" -Source "<SourceFolder>" [-Output "<OutFolder>"] [-Quality 0..100] [-Lossless] [-Width <px>] -Estimate
   ```
3. **Ask user to confirm**: Present the count, current size, estimated output size & savings, and destination folder in plain English, and ask if they want to proceed.
4. **Convert after confirmation**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<OPT>" -Source "<SourceFolder>" [-Output "<OutFolder>"] [-Quality 0..100] [-Lossless] [-Width <px>] -Yes
   ```
5. **Report actual results**: Images converted (and any failures), actual before -> after size (`%` smaller), and output folder path.

## Management Commands

- **Check status**: `... -Status`
- **Show help**: `... -Help`
- **View saved settings**: `... -Config`
- **Change & save default settings**: `... -SaveConfig [-Quality 0..100] [-Output "<OutFolder>"] [-Lossless:$true|$false] [-Width <px>]`
- **Reset settings**: `... -ResetConfig`
- **Setup / repair `cwebp.exe`**: Run `setup.ps1 [-Scope Global|Workspace]`, or `... -EnsureOnly`.

## macOS / Linux Fallback

Ensure `cwebp` is available (`brew install webp` / `apt-get install -y webp`, or fetch `libwebp` from `https://storage.googleapis.com/downloads.webmproject.org/releases/webp/`), preview image count + sample estimate + ask user to confirm, then convert `.jpg`, `.jpeg`, and `.png` recursively into `<SourceFolder>/optimized/` (skipping `optimized/`) with `cwebp -q 90`.
