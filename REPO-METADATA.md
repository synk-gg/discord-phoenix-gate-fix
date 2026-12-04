# Repository metadata

## Name

`discord-phoenix-gate-fix`

Alternatives:

- `phoenix-access-gate-fix`
- `discord-phoenix-no-gate`
- `sunbird-phoenix-windows`

## Short description (GitHub About, 350 char max)

One-step installer that removes the "This app isn't available for your account" screen from Discord Phoenix on Windows using Sunbird.

## About field

Removes the Discord Phoenix access gate on Windows. PowerShell script that downloads, verifies, and runs the Sunbird loader to open the gate, installing Discord Phoenix first if it's missing.

## Website

Leave empty, or the rendered README.

## Topics

```
discord
discord-phoenix
sunbird
access-gate
phoenix
discord-client
windows
powershell
loader
bypass
```

## Social preview

Title: Discord Phoenix without the access gate
Subtitle: Removes "This app isn't available for your account" on Windows.
Image: screenshot of the client open on the friends list, with no personal data.

## First release

Tag: `v1.0.0`
Title: `v1.0.0: installer and guide`
Notes:

```
- install.ps1: installs Discord Phoenix if missing, then downloads the official
  launcher, verifies its CRC32, and runs it.
- uninstall.ps1: reverts everything without touching Discord.
- README with requirements, daily use, verification, and troubleshooting.
```

## Pre-publish checklist

- [x] Replace `<your-user>/<your-repo>` in the README.
- [ ] Test `install.ps1` on a clean machine.
- [ ] Confirm the CRC in `version.json` still matches.
- [ ] Don't upload screenshots with chats, emails, or tokens.
- [ ] Keep the Terms of Service notice in the description if the repo is public.
