# Discord Phoenix without the access gate

**Removes the "This app isn't available for your account" screen from Discord Phoenix on Windows using Sunbird.**

[![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?logo=windows&logoColor=white)](#requirements)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)](#installation)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

If you installed Discord's new client (Discord Phoenix, `0.1.0.x`) and get this when you sign in:

> This app isn't available for your account
> This client is only available for select users. Log out to use another account.

this fixes it. It isn't a client mod or a manual `.exe` patch: it uses **Sunbird**, the loader that already ships the Discord Phoenix access gate bypass, plus a script that installs and verifies it in one step.

---

## What it does

- Installs Discord Phoenix from the build Sunbird supports (`0.1.0.2498`) if it's missing, checking size and SHA-256.
- Detects and uses the existing client if it's already installed.
- Installs the official Sunbird launcher and sets up `phoenix.dll`.
- Starts Discord Phoenix with the injected loader, which opens the access gate.
- Verifies the launcher's CRC32 against `assets.sunbird.tools/version.json` before running it.
- Never asks for your token, doesn't touch your account, and doesn't modify Discord's files beyond installing the client if it's missing.

## Requirements

- Windows 10 or 11, x86-64.
- PowerShell 5.1 or newer (ships with Windows).
- Internet on the first run.
- If Discord Phoenix is missing: about 1.6 GB free in `%TEMP%` during the install and about 700 MB on disk for the client.
- `tar.exe`, included with Windows 10 and 11.

## Installation

### Option A: script (recommended)

Download `install.ps1` from this repo and run it:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Or in one line, without downloading anything by hand:

```powershell
irm https://raw.githubusercontent.com/synk-gg/discord-phoenix-gate-fix/main/install.ps1 | iex
```

The script:

1. Looks for `%LOCALAPPDATA%\DiscordPhoenix\app`. If no client is there, it reads `update.sunbird.tools/discord.json`, downloads the build Sunbird supports, checks its size and SHA-256, decompresses it with brotli, and installs it into that folder.
2. Reads `assets.sunbird.tools/version.json` and gets the launcher's expected CRC32.
3. Downloads `sunbird-windows-x86_64.exe` from the latest official release.
4. Compares the CRC32; aborts on a mismatch.
5. Runs the launcher, which installs Sunbird and starts Discord Phoenix with the loader.

If Discord Phoenix is already installed, it skips step 1 and only does the bypass.

### Option B: manual

1. Download `sunbird-windows-x86_64.exe` from [the latest release](https://github.com/sunbird-tools/sunbird/releases/latest).
2. Check the CRC32 against `launcher_crcs` in <https://assets.sunbird.tools/version.json>.
3. Run it. It installs Sunbird in `%LOCALAPPDATA%\Sunbird` and starts Discord.

## Daily use

Open Discord **from Sunbird's shortcut**, not from Discord Phoenix's.

- Start Menu shortcut: `Sunbird`
- Or directly: `%LOCALAPPDATA%\Sunbird\sunbird.exe`

If you open `Discord Phoenix` on its own, the loader isn't injected and the screen comes back.

## Verify it worked

The client should open straight to your friends list, without the banner. The title bar shows the channel name or `Friends - Discord`.

To confirm from the inside, the loader writes to the process's stderr. Opening `sunbird.exe` from a console shows:

```
[phoenix INFO] access gate: open
```

## Uninstall

```powershell
& "$env:LOCALAPPDATA\Sunbird\sunbird.exe" --uninstall
```

That removes the shortcuts, the auto-start entry, and `%LOCALAPPDATA%\Sunbird`. It doesn't touch Discord or your session.

## How it works

Discord Phoenix decides whether to show the screen with `client_access::ClientAccessGate`. Sunbird injects `phoenix.dll` when the process starts and, before Discord runs its own code, rewrites the gate read:

- `open_access_gate` in `crates/runtime-desktop/src/lib.rs` writes `mov al, 2; ret` (x86-64) or `NO_GATE` (arm64), which means "no gate".
- The locator lives in `crates/sigs/src/locate.rs` and is anchored to the `desktop_access_gate_blocked` literal.
- On arm64 it also disables `client_access::enforced` so notifications arrive.

Everything happens in the local process. The loader doesn't send credentials anywhere, and Discord still handles your session.

## Troubleshooting

**The screen still appears.**
You're opening Discord Phoenix's shortcut. Close Discord and open `Sunbird`.

**The Discord Phoenix install fails.**
Check free space in `%TEMP%` (1.6 GB) and that `tar.exe` exists. If the SHA-256 doesn't match, the package changed: run the script again, since it reads the current pin from `discord.json`.

**Antivirus blocks the launcher.**
It's an unsigned executable. Add an exclusion for `%LOCALAPPDATA%\Sunbird` and try again.

**Discord updated and the banner came back.**
The loader updates itself on every start. Open Sunbird again.

**I want to revert.**
Run the uninstall command above.

## Disclaimer

This repo isn't affiliated with Discord or Sunbird. It's an installation guide for Sunbird's loader, which is third-party software. Bypassing the access gate may violate Discord's Terms of Service, and early access may change or close at any time. Use it at your own risk and only on your own account.

## Credits

- [Sunbird](https://sunbird.tools) and its code at [sunbird-tools/sunbird](https://github.com/sunbird-tools/sunbird): the loader and the gate bypass.
- Discord, for the client.

## License

The scripts in this repo are MIT. Sunbird and Discord keep their own licenses.
