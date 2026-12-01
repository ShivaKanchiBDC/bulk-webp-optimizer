---
name: bulk-webp-optimizer
description: >-
  Bulk-optimize JPG, JPEG, and PNG images to WebP (-q 80) while preserving the
  exact subfolder structure inside an `optimized` subfolder. Use whenever the
  user asks to optimize, compress, shrink, or convert a folder of images to WebP,
  especially for non-technical users.
---

# Bulk WebP Optimizer

Convert all `.jpg`, `.jpeg`, and `.png` images in a folder (and all subfolders) to `.webp` (`-q 80`), mirroring the original directory tree inside `<SourceFolder>\optimized`.

## Rules for Non-Technical Users

- **Never** ask the user to install software, edit `PATH`, download binaries, or run terminal commands.
- **Only** ask the user for what is missing — usually just: *"Which folder of images would you like me to optimize?"*
- Originals are never modified or deleted. Output always goes into `<SourceFolder>\optimized\...`.

## Steps

1. **Get the folder path**: If the user did not provide one, ask them for the folder path in plain English.
2. **Run the optimizer script**:
   - **Windows**:
     ```powershell
     powershell -ExecutionPolicy Bypass -File "<this-skill-dir>/scripts/optimize.ps1" -Source "<SourceFolder>"
     ```
     (Pass `-Quality <1-100>` only if the user specifically asked for a different quality; default is `80`.)
     The script automatically locates or downloads Google's official `cwebp.exe` if missing.
   - **macOS / Linux**: Ensure `cwebp` is available (install via `brew install webp` / `apt-get install -y webp`, or fetch `libwebp` from `https://storage.googleapis.com/downloads.webmproject.org/releases/webp/`), then convert `.jpg`, `.jpeg`, and `.png` recursively into `<SourceFolder>/optimized/` (skipping `optimized/`) with `cwebp -q 80`.
3. **Report a friendly summary**:
   - Number of images converted (and any failures, if > 0)
   - Total size before -> after and percentage saved
   - Exact path to the `optimized` folder
