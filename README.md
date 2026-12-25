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
- **Dashboard** below the clock: media player with cover and lyrics, a choice
  between several players, weather and the load of the computer
- **Lock screen** with clock, weather, music and load, also after some minutes
  without input
- **Launcher:** starts apps; type `<` to search the settings pages instead
- **Quick settings** with clipboard history, and sliders for volume and brightness
- **Notifications:** popups, notification center in groups per app, replies and
  do not disturb with an end time
- **Wallpaper switcher:** also creates the color scheme for the whole shell
- **Settings window:** system info, processes, services, displays, appearance,
  notifications, lock screen, audio, Bluetooth, batteries, network, keybinds,
  dashboard and Claude usage

## Requirements

Made for my own Arch Linux setup, so some parts may need changes on yours.

- Hyprland with a **Lua** config (keybinds, displays and window corners use it)
- `quickshell`, `matugen`, `awww`, `python`, `networkmanager`, `upower`
- JetBrainsMono Nerd Font and Font Awesome 7 Brands

Optional:

| Program | Used for |
| --- | --- |
| `ddcutil` or `brightnessctl` | screen brightness |
| `fastfetch` | system info |
| `mullvad` | VPN status |
| `wl-clipboard` | clipboard history |
| `claude` | Claude usage |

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

4. Create the colors once with `matugen image <wallpaper>`, then start
   `quickshell`.

`colors.json` and `config.json` (personal settings) are created on your computer
and are not part of this repository.

## Keybinds

Bind these commands in Hyprland:

| Command | Action |
| --- | --- |
| `qs ipc call launcher toggle` | launcher |
| `qs ipc call quick toggle` | quick settings |
| `qs ipc call notifications toggleCenter` | notification center |
| `qs ipc call wallpaper toggle` | wallpaper switcher |
| `qs ipc call settings toggle` | settings window |
| `qs ipc call bar toggle` | show or hide the bar |
| `quickshell --no-duplicate --path ~/.config/quickshell/lock.qml` | lock the screen |

## Online services

- Weather: [open-meteo.com](https://open-meteo.com), and `get.geojs.io` to find
  your place from your IP address
- Lyrics: [lrclib.net](https://lrclib.net)
