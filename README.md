# Discord Stereo Fix ⚡

A stereo installer for Discord. It replaces the Discord voice module with a patched
module, so voice chat runs in true stereo at a higher bitrate, with the low-pass and
high-pass filters removed.

Installer version: **4.1.0**
made by **sikimzo (0xp5)** - https://github.com/sikimzo/Discord-Stereo-Fix

---

## Features

| Feature | State |
| --- | --- |
| Force stereo (2 channels) | Yes |
| Maximum bitrate (248 kbps) | Yes |
| Sample rate 48 kHz | Yes |
| High-pass filter removed | Yes |
| Uncapped gain | Yes |
| Filterless, raw voice | Yes |
| FEC turned off | Yes |

What the installer adds on top of the patch:

| Feature | What it does |
| --- | --- |
| Clear menu | Shows every channel and its state: not installed, not patched, patched |
| Auto detection | Finds Stable, PTB and Canary, and every `app-*` folder inside them |
| Safe backup | Saves the original module once per Discord version, before it changes a file |
| Restore | Puts any saved backup back, from a list with date and size |
| Uninstall | One step to put the original files back |
| Verify | Compares the installed files with the module folder and reports each one |
| Backup folder | All backups live in one stable place, so a Discord update cannot lose them |
| Old backup import | Backups from older installer versions are moved into the new folder |
| Log | Every action is written to a log file with a date and time |
| Command line | Install, restore, verify and list backups without the menu |
| Multi folder patch | Patches all `app-*` folders of a channel, not only the last one found |

---

## Requirements

- Windows 10 or Windows 11
- Discord for Windows: Stable, PTB or Canary
- The `modules` folder must stay next to `installer.bat`
- No administrator rights needed, Discord lives in your own user folder
- PowerShell 5.1 or newer (part of Windows) for the zip steps

---

## Install

1. Download the newest release `.zip`.
2. Extract the whole `.zip`. Keep `installer.bat` and the `modules` folder together.
3. Close nothing by hand. The installer closes Discord itself and starts it again.
4. Run `installer.bat`.
5. Pick your channel: `1` Discord, `2` Discord PTB, `3` Discord Canary, or `A` for all.
6. Answer `Y` to the question. Wait for the `[OK] patched` line.
7. Open Discord and join a voice channel. Voice is now stereo.

> If Windows shows a SmartScreen warning, choose **More info** then **Run anyway**.
> The file is a plain batch script, you can open it in Notepad and read every line.

---

## Menu

```
  ╔═══════════════════════════════════════════════════════════
  ║  DISCORD STEREO FIX   installer v4.1.0
  ║  stereo - 248 kbps - clean full-band voice
  ╚═══════════════════════════════════════════════════════════
  Discord is not running.

  CHANNELS

   [1]  Discord           not patched  1 folder(s)
   [2]  Discord PTB       not installed
   [3]  Discord Canary    not installed

  ACTIONS

   [A]  Patch every detected channel
   [R]  Restore a saved backup
   [U]  Uninstall  - put the original files back
   [V]  Verify installed files
   [O]  Open the backup folder
   [L]  Open the log file
   [Q]  Quit
```

One key press moves you, no Enter needed.

| Key | Action |
| --- | --- |
| `1` `2` `3` | Patch that channel |
| `A` | Patch every channel that is installed |
| `R` | Restore: pick a channel, then pick a backup from the list |
| `U` | Uninstall: put the newest backup of a channel back |
| `V` | Verify: check every installed file against the module folder |
| `O` | Open the backup folder in Explorer |
| `L` | Open the log file in Notepad |
| `Q` | Quit |

---

## Command line

Useful for scripts, or when you do not want the menu.

```bat
installer.bat                       :: open the menu
installer.bat /install discord      :: patch one channel
installer.bat /install all /y       :: patch every detected channel, no questions
installer.bat /restore discord      :: put the newest backup back
installer.bat /uninstall ptb        :: same as restore, for PTB
installer.bat /verify all           :: check every channel
installer.bat /backups              :: list all backups
installer.bat /selftest             :: check this PC, the modules and the channels
installer.bat /version              :: print the installer version
installer.bat /help                 :: print the help
```

Channel names: `discord`, `ptb`, `canary`, `all`.

Exit codes: `0` success, `1` a step failed, `2` bad arguments.

---

## Where files go

The installer changes one folder per Discord app version:

```
%LOCALAPPDATA%\Discord\app-1.0.9275\modules\discord_voice-1\discord_voice
%LOCALAPPDATA%\DiscordPTB\app-1.0.1239\modules\discord_voice-1\discord_voice
%LOCALAPPDATA%\DiscordCanary\app-1.0.XXXX\modules\discord_voice-1\discord_voice
```

The `app-*` name and the `discord_voice-*` name change with every Discord build.
The installer reads them from your PC, you do not type them.

It writes these files of its own:

| Path | Content |
| --- | --- |
| `%LOCALAPPDATA%\DiscordStereoFix\backups\<channel>\backup_<app>_<module>.zip` | Original voice module |
| `%LOCALAPPDATA%\DiscordStereoFix\installer.log` | Date, time and result of every action |
| `<discord_voice>\.sikimzo-stereo` | Small marker file with the installer version |

A backup is made once per Discord app version. Patching again never overwrites it.
When Discord updates and gets a new `app-*` folder, a new backup is made for that
folder, and the old backup stays.

---

## Restore and uninstall

`Uninstall` = `Restore` of the newest backup, in one step.

1. Press `U` or `R`.
2. Pick the channel.
3. `U` asks one question. `R` shows the list, type the number, press Enter.

The installer closes Discord, removes the patched files, unpacks the backup and
starts Discord again. A backup made by an older installer version is found and
used too.

Backups are never deleted by the installer. To free space, delete old `.zip` files
in the backup folder.

---

## Verify

`Verify` reads every file in `modules` and compares it with the installed file by
size. It also looks for the patch marker.

```
  app-1.0.9255 / discord_voice-1.0.9255
       [OK] patched marker found

  Files checked: 10   Match: 10   Different: 0
  [OK] Every module file is in place.
```

If Discord updates itself, the new `app-*` folder has the original module again.
The menu then shows `not patched` for that channel. Patch it again.

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `Module files are missing` | Extract the full release zip. Keep the `modules` folder next to `installer.bat`. |
| `was not found on this PC` | Start Discord once, then run the installer again. Or pick the right channel. |
| `Copy failed` | Close Discord and try again. If it still fails, run the installer as administrator. |
| `Access is denied` | A Discord process still holds the file. Use Task Manager, end every Discord process, retry. |
| `Backup failed` | Check free space on the drive of `%LOCALAPPDATA%`. |
| No stereo after the patch | Open Discord settings, go to Voice, set the input mode to `Voice Activity` and turn off noise suppression. |
| Patch is gone after a Discord update | Normal. Discord replaces the module. Patch the new folder. |
| Voice sounds broken | Press `U` to uninstall, then `1` to patch again. If it stays broken, uninstall and reinstall Discord. |
| Windows blocks the file | SmartScreen: **More info** then **Run anyway**. |

Run `installer.bat /selftest` to get a report of the PC, the module files and the
detected channels.

---

## Notes

- Patched module made by sikimzo. Discord can detect a changed module. Use it at
  your own risk, on your own account.
- The installer only touches the `discord_voice` module folder and its own folder
  in `%LOCALAPPDATA%\DiscordStereoFix`.
- Backups are the only way back. Do not delete them before you are sure you do not
  want the original files again.
- A Discord update can reset the patch at any time. Run the installer again after
  each update.

---

## Project layout

```
Discord-Stereo-Fix/
├── installer.bat     the installer (menu, backup, restore, verify, log)
├── modules/          the patched voice module that gets copied
│   ├── discord_voice.node
│   ├── index.js
│   ├── manifest.json
│   ├── package.json
│   ├── mediapipe.dll
│   ├── audio_effects_helper.exe
│   ├── gpu_encoder_helper.exe
│   └── *.tflite
└── README.md
```

---

## Support

- Discord: `0xp5` (sikimzo)
- Server: https://discord.gg/PgKq2HzDGg
- Repository: https://github.com/sikimzo/Discord-Stereo-Fix
