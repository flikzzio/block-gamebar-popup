<div align="center">

# block-gamebar-popup

**Get rid of the "Get an app to open this 'ms-gamebar' link" popup on Windows.**

![Windows 10 | 11](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4)
![PowerShell 5.1+](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE)
![No admin needed](https://img.shields.io/badge/admin-not%20needed-2ea44f)

</div>

The popup shows up when a game, <kbd>Win</kbd> + <kbd>G</kbd> or a controller's Xbox button tries to open Xbox Game Bar after Game Bar has been removed.

## Quick start

Paste into PowerShell:

```powershell
irm https://raw.githubusercontent.com/flikzzio/block-gamebar-popup/main/Block-GameBarPopup.ps1 | iex
```

## Undo

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/flikzzio/block-gamebar-popup/main/Block-GameBarPopup.ps1))) -Undo
```

## Run from a file

If you'd rather read the script before running it, download [`Block-GameBarPopup.ps1`](Block-GameBarPopup.ps1), then in that folder:

```powershell
# apply
powershell -ExecutionPolicy Bypass -File .\Block-GameBarPopup.ps1

# undo
powershell -ExecutionPolicy Bypass -File .\Block-GameBarPopup.ps1 -Undo
```

## What it changes

Only the current user's registry (`HKCU`):

| Change | Effect |
| --- | --- |
| Handler for `ms-gamebar`, `ms-gamebarservices`, `ms-gamingoverlay` | These links open `systray.exe`, which does nothing. An existing handler is left alone. |
| `AppCaptureEnabled` = `0` | Turns off game capture. |
| `GameDVR_Enabled` = `0` | Turns off Game DVR recording. |
| `UseNexusForGameBarEnabled` = `0` | The Xbox button no longer opens Game Bar. |

The previous values are saved, so undo puts them back.

> [!NOTE]
> If you still use Xbox Game Bar, don't run this.
