# Quickshell config

My desktop shell for Hyprland, built with [Quickshell](https://quickshell.org).

> [!IMPORTANT]
> **This project was written by AI.** The code and this README were written by
> Claude (Anthropic). I only gave the prompts and said what I wanted. Expect
> bugs, and read the code before you use it. No warranty of any kind.

## Features

- **Bar:** workspaces, open windows, tray, clock, load of the computer, weather,
  Claude usage, volume, network, VPN, Bluetooth and battery, with details on
  hover
- **Dashboard** below the clock: how long the computer was on today and since its
  last start, how long you used each program, and your activity on GitHub
- **Lock screen** with clock, weather, music and load. It can also lock by itself
  after some minutes without input (off by default, see the settings). After too
  many wrong passwords it shows how long the system locks you out; the root
  password ends that earlier
- **Launcher:** starts apps; type `<` to search the settings pages instead
- **Quick settings** with sliders for volume and brightness and a media player with
  lyrics and a choice between several players; the second tab has the calendar,
  weather, appointments and notes to check off
- **Calendar and notes** from calcurse, with reminders
- **Night light** by hand or between two times of day, **power plans** on laptops
  and all times in 24 or 12 hours
- **Notifications:** popups, notification center with new and older ones in groups
  per app, replies and do not disturb with an end time
- **Wallpaper switcher:** also creates the color scheme for the whole shell
- **Settings window:** system info, processes, services, displays, appearance,
  notifications, lock screen, audio, Bluetooth, batteries, network, keybinds,
  dashboard and Claude usage

## Requirements

Made for my own Arch Linux setup, so some parts may need changes on yours.

You need Hyprland with a **Lua** config, because keybinds, displays and window
corners use it. All packages below are in the official Arch repositories.

Needed:

```bash
sudo pacman -S --needed hyprland quickshell matugen awww imagemagick python calcurse \
    networkmanager bluez upower pipewire-audio wireplumber libnotify \
    polkit hyprpolkitagent iproute2 iputils procps-ng ttf-jetbrains-mono-nerd
```

| Package | Used for |
| --- | --- |
| `quickshell`, `hyprland` | the shell itself |
| `awww`, `matugen`, `imagemagick` | wallpaper, its colors and the previews |
| `python` | helper scripts |
| `calcurse` | appointments and notes in all calendars |
| `networkmanager`, `iproute2`, `iputils` | network |
| `bluez` | Bluetooth |
| `upower` | batteries |
| `pipewire-audio`, `wireplumber` | volume and the sound of notifications |
| `libnotify` | messages of the shell and reminders |
| `polkit`, `hyprpolkitagent` | asks for the password, e.g. for system services |
| `procps-ng` | list of processes |
| `ttf-jetbrains-mono-nerd` | text and icons |

Optional, the rest works without them:

| Package | Used for |
| --- | --- |
| `ddcutil` | brightness of external monitors |
| `hyprsunset` | night light |
| `power-profiles-daemon` | power plans in the battery panel |
| `brightnessctl` | brightness of a laptop screen |
| `fastfetch` | system info |
| `github-cli` | GitHub activity, after signing in with `gh auth login` |
| `mullvad-vpn` | VPN status and settings |
| `kitty` | launcher: apps that run in a terminal |
| `rmpc`, `mpc` | window and lyrics of the music player MPD |
| `ffmpeg` | lyrics stored inside of music files |
| `lua` | checks the display settings before they are saved |
| [Claude Code](https://claude.com/claude-code) | Claude usage |

Some parts belong to [my Hyprland config](https://github.com/Tschonitsch/hypr) and
not to this repository:

| File there | Used for |
| --- | --- |
| `scripts/gamemode.sh` | game mode button |
| `rules/apps.lua` | lets the settings window float and turns off Hyprland's own animations for the bar and panels |
| `decoration/rounding.lua` | keeps the window corners like in the settings after a reload |

The displays page changes the `hl.monitor()` calls in your Hyprland config. The
version before is kept next to it as a `.bak` file.

## Setup

1. Clone this repository to `~/.config/quickshell`.
2. Save this as `~/.config/matugen/templates/quickshell.json`:

   ```json
   {
       "background": "{{colors.surface.default.hex}}",
       "surface": "{{colors.surface_container.default.hex}}",
       "surfaceHi": "{{colors.surface_container_high.default.hex}}",
       "text": "{{colors.on_surface.default.hex}}",
       "subtext": "{{colors.on_surface_variant.default.hex}}",
       "textMuted": "{{colors.outline.default.hex}}",
       "accent": "{{colors.primary.default.hex}}",
       "accentText": "{{colors.on_primary.default.hex}}",
       "border": "{{colors.outline.default.hex}}",
       "borderSubtle": "{{colors.outline_variant.default.hex}}",
       "error": "{{colors.error.default.hex}}",
       "errorBright": "{{colors.on_error_container.default.hex}}"
   }
   ```

3. Add it to `~/.config/matugen/config.toml`:

   ```toml
   [templates.quickshell]
   input_path = "~/.config/matugen/templates/quickshell.json"
   output_path = "~/.config/quickshell/colors.json"
   ```

4. Put your wallpapers into `~/Pictures/Wallpapers`. For another folder, change
   `folder` under `wallpaper` in `config.json` after the first start.
5. Create the colors once with `matugen image <wallpaper>`, then start
   `quickshell`.
6. The bar is off at first. Show it with `qs ipc call bar open`, this is
   remembered.
7. Start these at login, in the Lua config of Hyprland:

   ```lua
   hl.exec_cmd("awww-daemon")
   hl.exec_cmd("quickshell")
   hl.exec_cmd("systemctl --user start hyprpolkitagent")
   hl.exec_cmd("calcurse --daemon")
   ```

8. For a reminder 10 minutes before each appointment, put this into
   `~/.config/calcurse/conf`:

   ```
   notification.notifyall=all
   notification.warning=600
   notification.command=python3 ~/.config/quickshell/calendar/calcurse.py remind
   daemon.enable=yes
   ```

A picture saved as `~/.face` is shown on the lock screen.

## Your data

`colors.json` and `config.json` (personal settings) are created on your computer
and are not part of this repository. The screen time, your GitHub activity and the
Claude limits are saved in `~/.local/state/quickshell`. The screen time is kept for
7 days and never leaves your computer.

## Keybinds

Bind these commands in Hyprland:

| Command | Action |
| --- | --- |
| `qs ipc call launcher toggle` | launcher |
| `qs ipc call quick toggle` | quick settings |
| `qs ipc call notifications toggleCenter` | notification center |
| `qs ipc call wallpaper toggle` | wallpaper switcher |
| `qs ipc call settings toggle` | settings window |
| `qs ipc call settings page Keybinds` | settings window on this page |
| `qs ipc call notifications dnd` | do not disturb |
| `qs ipc call bar toggle` | show or hide the bar |
| `qs ipc call nightlight toggle` | night light |
| `quickshell --no-duplicate --path ~/.config/quickshell/lock.qml` | lock the screen |

## Online services

- Weather: [open-meteo.com](https://open-meteo.com), and `get.geojs.io` to find
  your place from your IP address
- Lyrics: [lrclib.net](https://lrclib.net)
- GitHub activity: [github.com](https://github.com), only when you are signed in
- Claude usage: asked through Claude Code, only when it is installed

## Credits

The notification sounds come from the Ocean, COSMIC and elementary sound themes.
Their sources and licenses are in
[notifications/sounds](notifications/sounds/README.md).
