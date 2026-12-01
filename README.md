# Bulk WebP Optimizer

Convert `.jpg`, `.jpeg`, and `.png` images in any folder (and subfolders) to `.webp` (`-q 80`), keeping your exact folder structure inside `<Folder>\optimized` without touching originals.

## 1. One-Time Install (Paste into Your AI Assistant)

```text
Install the bulk-webp-optimizer skill globally from https://github.com/ShivaKanchiBDC/bulk-webp-optimizer
```

## 2. Optimize Images (Paste Anytime)

```text
Optimize all images in C:\Users\YourName\Pictures\MyFolder
```

Output goes to `C:\Users\YourName\Pictures\MyFolder\optimized\...` mirroring all subfolders.

---

## For AI Assistants (Automated Setup)

Downloads the repo, installs globally to `~/.agents/skills/bulk-webp-optimizer`, and provisions `cwebp.exe` automatically (no `git` or manual steps required):

```powershell
$p = "$env:TEMP\bwo"
Invoke-WebRequest "https://github.com/ShivaKanchiBDC/bulk-webp-optimizer/archive/refs/heads/main.zip" -OutFile "$p.zip" -UseBasicParsing
Expand-Archive "$p.zip" $p -Force
powershell -ExecutionPolicy Bypass -File "$p\bulk-webp-optimizer-main\setup.ps1"
Remove-Item "$p.zip", $p -Recurse -Force
```

*(Pass `-Scope Workspace` to `setup.ps1` if you want a workspace-only install instead of global.)*
