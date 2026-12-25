# block-gamebar-popup

Stops this Windows popup from appearing:

> **Get an app to open this 'ms-gamebar' link**

It shows up when a game, `Win+G` or a controller's Xbox button tries to open Xbox Game Bar after Game Bar has been removed.

## Use

Download `Block-GameBarPopup.ps1`, open PowerShell in that folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Block-GameBarPopup.ps1
```

No administrator rights needed.

## Undo

```powershell
powershell -ExecutionPolicy Bypass -File .\Block-GameBarPopup.ps1 -Undo
```

## What it changes

All changes are under the current user's registry (`HKCU`):

- Registers a do-nothing handler (`systray.exe`) for `ms-gamebar`, `ms-gamebarservices` and `ms-gamingoverlay` links. An existing handler is left alone.
- Sets `AppCaptureEnabled`, `GameDVR_Enabled` and `UseNexusForGameBarEnabled` to `0`, which turns off game capture and the Xbox button shortcut. The previous values are saved for `-Undo`.

If you still use Xbox Game Bar, don't run this.
