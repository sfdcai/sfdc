# sfdc

Lightweight Windows keep-awake utility (similar to Zhorn Caffeine / `sfdc`).

## Files

- **`sfdc.bat`** — Double-click launcher that invokes `sfdc.ps1` with `-NoProfile -ExecutionPolicy Bypass` and forwards any CLI arguments (`%*`). Close the console window to stop.
- **`sfdc.ps1`** — PowerShell script that prevents Windows from sleeping or locking by:
  1. Calling `kernel32.dll`'s `SetThreadExecutionState` with `ES_CONTINUOUS | ES_SYSTEM_REQUIRED` (and optionally `ES_DISPLAY_REQUIRED` via `-KeepDisplayOn`).
  2. Sending an unmapped `{F15}` keystroke via `WScript.Shell` every `Seconds` (default `59`s) to register user activity without side effects.
  3. Restoring normal sleep settings (`ES_CONTINUOUS`) in a `finally` block when stopped or when `-Minutes` expires.

## Usage

Double-click `sfdc.bat`, or run from PowerShell:

```powershell
.\sfdc.ps1
.\sfdc.ps1 -Minutes 90
.\sfdc.ps1 -Seconds 30 -KeepDisplayOn
```
