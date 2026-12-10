# Bulk WebP Optimizer

Convert `.jpg`, `.jpeg`, and `.png` images in any folder (and subfolders) to `.webp` (`-q 90`), keeping your exact folder structure inside `<Folder>\optimized` without touching originals.

> **100% Local Processing:** All images are optimized locally on your machine using your CPU via Google's official [`cwebp`](https://developers.google.com/speed/webp/docs/cwebp) encoder—nothing is uploaded to the cloud.

![Bulk WebP Optimizer Overview](assets/bulk-webp-optimizer-overview.jpg)

## 1. Install (Paste into Your AI Assistant)

```text
Install the bulk-webp-optimizer skill globally from https://github.com/ShivaKanchiBDC/bulk-webp-optimizer
```

## 2. Use (Paste Anytime)

```text
Optimize all images in C:\Users\YourName\Pictures\MyFolder
```

## Commands & Settings (Plain English or Script)

Ask your AI in plain English, or run `optimize.ps1` directly:

| Action | Ask Your AI | Script Command |
| :--- | :--- | :--- |
| **Setup** | *"Install bulk-webp-optimizer globally"* | `powershell -ExecutionPolicy Bypass -File .\setup.ps1` |
| **Help** | *"Show bulk-webp-optimizer help"* | `optimize.ps1 -Help` |
| **Status** | *"Check bulk-webp-optimizer status"* | `optimize.ps1 -Status` |
| **View Settings** | *"Show my WebP optimizer settings"* | `optimize.ps1 -Config` |
| **Change Defaults** | *"Set WebP quality to 85 and output to D:\WebP"* | `optimize.ps1 -SaveConfig -Quality 85 -Output "D:\WebP"` |
| **Reset Defaults** | *"Reset WebP optimizer settings"* | `optimize.ps1 -ResetConfig` |
| **One-off Override** | *"Optimize C:\Photos at quality 80, lossless, width 1200"* | `optimize.ps1 -Source "C:\Photos" -Quality 80 -Lossless -Width 1200 -Yes` |
| **Estimate Only** | *(Automatic before optimizing)* | `optimize.ps1 -Source "C:\Photos" -Estimate` |

---

## For AI Assistants (Automated Setup)

Downloads the repo, installs globally to `~/.agents/skills/bulk-webp-optimizer`, and provisions `cwebp.exe` automatically:

```powershell
$p = "$env:TEMP\bwo"
Invoke-WebRequest "https://github.com/ShivaKanchiBDC/bulk-webp-optimizer/archive/refs/heads/main.zip" -OutFile "$p.zip" -UseBasicParsing
Expand-Archive "$p.zip" $p -Force
powershell -ExecutionPolicy Bypass -File "$p\bulk-webp-optimizer-main\setup.ps1"
Remove-Item "$p.zip", $p -Recurse -Force
```

*(Pass `-Scope Workspace` to `setup.ps1` for a workspace-only install instead of global.)*
