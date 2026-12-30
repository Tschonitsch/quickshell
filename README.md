# Quickshell config

My desktop shell for Hyprland, built with [Quickshell](https://quickshell.org).

### [Install](#with-the-installer) · [Features](#features) · [Requirements](#requirements) · [Keybinds](#keybinds) · [Your data](#your-data) · [Online services](#online-services) · [Credits](#credits)

> [!IMPORTANT]
> **This project was written by AI.** The code and this README were written by
> Claude (Anthropic). I only gave the prompts and said what I wanted. Expect
> bugs, and read the code before you use it. No warranty of any kind.

## Features

The panels at the left, at the right and below the clock have two tabs each; Tab
switches between them. Below the clock the mouse has to be over the panel for it.

### Bar

- Workspaces and clock; the windows of that monitor (or of all) and the tray in a list below the program name
- Load of processor, graphics card and memory, weather and Claude usage
- One group with volume, network, VPN, Bluetooth, the phone and, on laptops,
  the battery
- **Phone** (KDE Connect): a panel shaped like a phone with its signal, charge,
  music and notifications, which can be answered. Drop files on it, send the
  clipboard, open its files and text messages, mirror its screen
- Rings around the icons on the right show their state, and a number can stand
  next to them. Both can be switched (Settings, Appearance, Top Bar)
- The panels of the bar, the side menus and the launcher open in one of seven
  ways: slide, genie, drop, rubber band, capsule, blocks or ink (Settings,
  Appearance, Top Bar), at five speeds
- Details appear while the mouse is over an item. The battery panel also
  switches the power plan: power saver, balanced or performance
- **Tools** next to the workspaces: a screenshot or a recording of an area, a
  window or the whole screen, and a color picker
- Red icons in the group of the clock while a program uses the **microphone, camera or
  screen**. While you record they also show the time, a click stops the recording
- **Dashboard** below the clock: your activity on GitHub and background sounds
- **Sounds:** rain, thunder, wind, forest, birds, a stream, waves, a fire and
  crickets, mixed as you like, each with its own volume. All are off until you turn
  them on. Real recordings, see [sounds/](sounds/README.md)

### Left panel

- **Controls:** tiles for game mode, do not disturb, dark mode, the bar, Wi-Fi,
  Bluetooth, microphone, wallpaper, settings and night light; sliders for
  brightness and volume; a media player with lyrics and a choice between several
  players; lock, log out, restart and shut down. The pencil beside the clock lets
  you drag the tiles into another order and take them away; the plus adds them
  again, also screenshot, recording, color picker and sound
- **Planner:** the week with its weather, the chosen day hour by hour, its
  appointments, and notes to check off. Add, edit and remove them right there;
  the `?` shows how to type a time and entries over several days
- **Notes:** one line each, a click opens a longer one, the circle checks it off
  and the grip under the mouse drags it where it belongs
- **Days:** today is filled, the chosen day outlined. A line joins the days an
  entry runs over, a dot marks a day with appointments of its own

### Notifications

- Popups, replies, do not disturb with an end time
- A center with notifications, stacked per app, the screen time and the clipboard. A
  click opens the stack; only the strip with the x at the right edge removes a
  notification
- **Screen time:** how long the computer was on today and since its last start, and
  how long you used each program
- Without notifications it shows how many arrived today, from which apps and
  when
- Rules hide notifications of a program that you never want to see, see
  [Hide notifications](#hide-notifications)

### Everything else

- **Lock screen** with clock, weather, music and load. It can also lock by itself
  after some minutes without input (off by default, see the settings). After too
  many wrong passwords it shows how long the system locks you out; the root
  password ends that earlier
- **Launcher:** starts apps; type `<` to search the settings pages instead
- **Calendar and notes** from calcurse, with reminders; the dashboard page shows
  two months next to the weather, the appointments and the notes
- **Battery warnings** for a laptop and connected devices: at a chosen percentage a
  notification, another power profile or less brightness
- **Night light** by hand or between two times of day, with adjustable strength
- **Wallpaper switcher:** also creates the color scheme for the whole shell
- **Settings window:** system info, processes, services, displays, audio, screen time,
  Bluetooth, batteries, network, appearance, night light, notifications, lock
  screen, keybinds, dashboard and Claude usage. It installs and removes packages
  from the official repositories and the AUR, and icons mark its cards and rows
- All times in 24 or 12 hours (Settings, Appearance, Clock)
- Menus and windows only load while they are open

## Requirements

Made for my own Arch Linux setup, so some parts may need changes on yours.

You need Hyprland with a **Lua** config, because keybinds, displays and window
corners use it. All packages below are in the official Arch repositories.

Needed:

```bash
sudo pacman -S --needed hyprland quickshell matugen awww imagemagick python calcurse \
    networkmanager bluez bluez-utils upower pipewire-audio wireplumber libnotify \
    polkit hyprpolkitagent iproute2 iputils procps-ng ttf-jetbrains-mono-nerd
```

| Package | Used for |
| --- | --- |
| `quickshell`, `hyprland` | the shell itself |
| `awww`, `matugen`, `imagemagick` | wallpaper, its colors and the previews |
| `python` | helper scripts |
| `calcurse` | appointments and notes in all calendars |
| `networkmanager`, `iproute2`, `iputils` | network |
| `bluez`, `bluez-utils` | Bluetooth |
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
| [HyprCapture](https://github.com/gfhdhytghd/HyprCapture) | screenshots and recordings from the bar |
| `hyprpicker`, `wl-clipboard` | color picker in the bar (hidden without `hyprpicker`), clipboard in the notification center |
| `power-profiles-daemon` | power plans in the battery panel, its service has to run |
| `brightnessctl` | brightness of a laptop screen |
| `fastfetch` | system info |
| `qt6-multimedia` | the background sounds below the clock |
| `github-cli` | GitHub activity, after signing in with `gh auth login` |
| `mullvad-vpn` | VPN status and settings |
| `scrcpy` | the screen of the phone in a window, needs USB or wireless debugging on the phone |
| `kdeconnect`, `zenity`, `sshfs` | the phone in the bar (hidden without `kdeconnect`), choosing files to send, opening its files |
| `kitty` | launcher: apps that run in a terminal, installing and removing packages in the settings |
| [yay](https://github.com/Jguer/yay) | the AUR in the package settings, installed from the AUR itself |
| `rmpc`, `mpc` | window and lyrics of the music player MPD |
| `ffmpeg` | lyrics stored inside of music files |
| `lua` | checks the display settings before they are saved |
| [Claude Code](https://claude.com/claude-code) | Claude usage |

All optional ones at once (leave out what you do not need):

```bash
sudo pacman -S --needed hyprsunset power-profiles-daemon ddcutil brightnessctl \
    fastfetch github-cli kitty rmpc mpc ffmpeg lua hyprpicker wl-clipboard kdeconnect zenity sshfs scrcpy qt6-multimedia
sudo systemctl enable --now power-profiles-daemon
```

For the phone, install the KDE Connect app on it, keep both in the same network
and pair them once (`kdeconnect-app`). A firewall has to allow the ports 1714 to
1764 (TCP and UDP). Notifications appear after they were allowed in the app.

Mullvad and Claude Code are installed their own way. HyprCapture is a plugin of
Hyprland, its page describes how to add it. It leaves sound logs next to the
videos; after a recording the shell moves them to the trash. If the sound could
not be added to a video, its files stay.

Some parts belong to [my Hyprland config](https://github.com/Tschonitsch/hypr) and
not to this repository:

| File there | Used for |
| --- | --- |
| `scripts/gamemode.sh` | game mode button |
| `rules/apps.lua` | lets the settings window float and turns off Hyprland's own animations for the bar and panels |
| `decoration/rounding.lua` | keeps the window corners like in the settings after a reload |

The displays page changes the `hl.monitor()` calls in your Hyprland config. The
version before is kept next to it as a `.bak` file.

The same page chooses the monitors the shell is shown on: bar, menus and popups.
The frame and the lock screen stay on all of them.

## Setup

### With the installer

```bash
git clone https://github.com/Tschonitsch/quickshell.git
bash quickshell/install.sh
```

It asks one by one whether to install this shell, the
[Hyprland](https://github.com/Tschonitsch/hypr),
[Matugen](https://github.com/Tschonitsch/matugen) and
[Kitty](https://github.com/Tschonitsch/kitty) config and the packages. Configs you
already have are moved to `~/.config/backup-<date>/`, nothing is deleted. The
Hyprland config is made for one PC, so check monitors and keyboard afterwards.

### By hand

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

The automatic lock can wait for videos. That means any program that keeps the
screen awake, which some do without playing anything. If the screen never locks,
turn "Wait for videos" off under Settings, Lock Screen.

### Hide notifications

The rules are in `config.json`, under `notifications`. Changes apply as soon as the
file is saved:

```json
"hidden": [
    { "app": "HyprCapture", "text": "recording" },
    { "app": "Some program" }
]
```

`app` is the name of the program. With `text` only notifications whose title or
text starts with it are hidden, without it all of the program. At first there are
rules for the messages of HyprCapture about a recording, because the bar shows it
already.

## Your data

`colors.json` and `config.json` (personal settings) are created on your computer
and are not part of this repository. The screen time, your GitHub activity and the
Claude limits are saved in `~/.local/state/quickshell`. The screen time is kept for
7 days and never leaves your computer. Of notifications only the number per app
and hour is kept, for 7 days.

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
| `qs ipc call battery demo` | a pretend battery, to see its panel without one |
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
