# Forge Your Windows! - Lite

A minimal Windows post-installation setup script.

Forge Your Windows! Lite helps automate the boring parts of setting up a fresh Windows install: basic privacy tweaks, Explorer settings, app installs, Windows Update, and a few quality-of-life fixes.

No GUI. No wizard. No nonsense. Just PowerShell doing the dirty work.

## Features

- Automatic relaunch with Administrator privileges
- Create a System Restore Point
- Privacy tweaks
  - Disable Telemetry
  - Disable Bing Search
  - Disable Web Search
  - Disable Windows Ads
  - Disable Suggested Apps
  - Disable Activity History
  - Disable Feedback Requests

- Explorer tweaks
  - Show File Extensions
  - Show Hidden Files

- Enable Dark Mode
- Disable Fast Startup
- Launch Windows Update
- Install applications from `assets/apps.json`
- Detect bundled Winhance config file

## Supported Installer Types

- `winget`
- `url` - direct download
- `powershell` - PowerShell command

## Project Structure

```text
ForgeYourWindows/
├── assets/
│   ├── apps.json
│   └── FYW_Winhance.winhance
├── ForgeYourWindows.ps1
└── README.md
```

## apps.json

Applications are defined inside `assets/apps.json`.

Example:

```json
{
  "name": "Spotify",
  "type": "winget",
  "id": "Spotify.Spotify"
}
```

Optional Microsoft Store source example:

```json
{
  "name": "Wintoys",
  "type": "winget",
  "id": "9p8ltpgcbzxd",
  "source": "msstore"
}
```

Direct URL example:

```json
{
  "name": "Example App",
  "type": "url",
  "url": "https://example.com/installer.exe"
}
```

PowerShell command example:

```json
{
  "name": "Example Script",
  "type": "powershell",
  "command": "Write-Host \"Hello from PowerShell\""
}
```

## Usage

Open PowerShell in the project folder and run:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\ForgeYourWindows.ps1
```

If the script is not running with Administrator privileges, it will automatically relaunch itself as Administrator.

## Winhance Config

This repository includes:

```text
assets/FYW_Winhance.winhance
```

The script currently detects the config file, but does not automatically import it.

Import it manually from Winhance if needed. Automatic import may be added later if Winhance exposes a stable CLI import/apply command.

## Compatibility

Forge Your Windows! Lite is intended for Windows 10 and Windows 11.

Some tweaks are version-specific. Windows 11-only settings such as Widgets or Chat may have no effect on Windows 10.

## Roadmap

- [ ] Windows debloating
- [ ] Windows Features (WSL, Hyper-V, Sandbox, etc.)
- [ ] Additional registry tweaks
- [ ] Power plan configuration
- [ ] GPU driver installation
- [ ] Configuration export/import
- [ ] Chocolatey support
- [ ] GitHub Releases installer
- [ ] Portable application support
- [ ] Silent installer support
- [ ] Configuration profiles (Gaming, Developer, Workstation)
- [ ] Logging
- [ ] Rollback support
- [ ] Graphical user interface (GUI)

## Disclaimer

Use at your own risk.

The script modifies Windows settings and registry values. A restore point is recommended before applying tweaks, unless you enjoy debugging Windows for sport.
