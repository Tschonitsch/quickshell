#!/usr/bin/env bash
# install.sh
# Installs this Quickshell config and, if wanted, the Hyprland, Matugen and Kitty
# config that go with it. Every part is asked for on its own. Nothing is deleted:
# what is already there is moved to ~/.config/backup-<date>/ first.

set -euo pipefail

github="https://github.com/Tschonitsch"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
backup="$config/backup-$(date +%Y%m%d-%H%M%S)"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
done_parts=()
failed_parts=()

needed=(hyprland quickshell matugen awww imagemagick python calcurse networkmanager
    bluez upower pipewire-audio wireplumber libnotify polkit hyprpolkitagent iproute2
    iputils procps-ng ttf-jetbrains-mono-nerd git)
optional=(hyprsunset power-profiles-daemon ddcutil brightnessctl fastfetch github-cli
    kitty rmpc mpc ffmpeg lua)

# ---------- Questions ----------
# Only "y" or "yes" means yes; just Enter keeps everything as it is.
ask() {
    local answer=""
    read -r -p "$1 [y/N] " answer || true
    [[ "$answer" =~ ^([yY]|[yY][eE][sS]|[jJ]|[jJ][aA])$ ]]
}

# ---------- Backup ----------
# Moves a folder or file of the config into the backup folder.
keep() {
    local name="$1"
    [[ -e "$config/$name" || -L "$config/$name" ]] || return 0
    mkdir -p "$backup"
    mv "$config/$name" "$backup/$name"
    echo "    Old $name moved to $backup/$name"
}

# ---------- Install ----------
# Downloads first and only then moves the old folder away, so a failed download
# leaves everything as it was.
install_part() {
    local name="$1" source="$2" temp
    if [[ -d "$config/$name" && "$(cd "$config/$name" && pwd -P)" == "$here" ]]; then
        echo "    $name is the folder this script runs from, left as it is."
        done_parts+=("$name")
        return
    fi
    temp="$(mktemp -d "$config/.install-XXXXXX")"
    if ! git clone --quiet "$source" "$temp/$name"; then
        echo "    Could not download $name, nothing changed."
        rm -rf "$temp"
        failed_parts+=("$name")
        return
    fi
    # From a local copy: updates still come from GitHub.
    if [[ "$source" != http* ]]; then
        git -C "$temp/$name" remote set-url origin "$github/$name.git"
    fi
    keep "$name"
    mv "$temp/$name" "$config/$name"
    rmdir "$temp"
    echo "    $name installed."
    done_parts+=("$name")
}

installed() {
    [[ " ${done_parts[*]-} " == *" $1 "* ]]
}

# ---------- Only the Colors of the Shell ----------
# For those who keep their own Matugen config: adds the one template the shell
# needs. The old config is copied to the backup folder first.
add_template() {
    local file="$config/matugen/config.toml"
    if [[ -f "$file" ]] && grep -q '^\[templates\.quickshell\]' "$file"; then
        echo "    Your Matugen config already has it."
        return
    fi
    if [[ -e "$config/matugen" ]]; then
        mkdir -p "$backup"
        cp -a "$config/matugen" "$backup/matugen"
        echo "    Copy of your Matugen config: $backup/matugen"
    fi
    mkdir -p "$config/matugen/templates"
    cat > "$config/matugen/templates/quickshell.json" <<'EOF'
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
EOF
    [[ -f "$file" ]] || printf '[config]\n' > "$file"
    cat >> "$file" <<EOF

[templates.quickshell]
input_path = "$config/matugen/templates/quickshell.json"
output_path = "$config/quickshell/colors.json"
EOF
    echo "    Template added."
}

# ---------- Start ----------
if [[ $EUID -eq 0 ]]; then
    echo "Run this as your own user, not as root." >&2
    exit 1
fi
if ! command -v git > /dev/null; then
    echo "git is needed: sudo pacman -S git" >&2
    exit 1
fi
mkdir -p "$config"

echo "Each part is asked for on its own. Existing configs are moved to"
echo "$backup, nothing is deleted."
echo

if ask "Install the Quickshell config (the shell itself)?"; then
    if [[ -f "$here/shell.qml" && -d "$here/.git" ]]; then
        install_part quickshell "$here"
    else
        install_part quickshell "$github/quickshell.git"
    fi
fi

echo
echo "The Hyprland config is made for the author's PC: monitors, keyboard layout"
echo "and keybinds may not fit yours. Look at monitors.lua and hardware/ after."
if ask "Install the Hyprland config?"; then
    install_part hypr "$github/hypr.git"
fi

echo
echo "The Matugen config also colors other programs (Discord, Neovim, Steam and"
echo "more) and writes into their folders."
if ask "Install the Matugen config?"; then
    install_part matugen "$github/matugen.git"
fi

echo
if ask "Install the Kitty config?"; then
    install_part kitty "$github/kitty.git"
fi

if installed quickshell && ! installed matugen; then
    echo
    if ask "Add the color template of the shell to your Matugen config? Without it the colors never change."; then
        add_template
    fi
fi

# ---------- Packages ----------
if command -v pacman > /dev/null; then
    echo
    if ask "Install the needed packages with pacman? (asks for your password)"; then
        sudo pacman -S --needed "${needed[@]}" || echo "Packages were not installed."
    fi
    echo
    if ask "Also the optional ones (night light, power plans, brightness, ...)?"; then
        if sudo pacman -S --needed "${optional[@]}"; then
            if ask "Turn on the service for the power plans?"; then
                sudo systemctl enable --now power-profiles-daemon || echo "Service not started."
            fi
        else
            echo "Packages were not installed."
        fi
    fi
fi

# ---------- Result ----------
echo
echo "Installed: ${done_parts[*]-nothing}"
if [[ ${#failed_parts[@]} -gt 0 ]]; then
    echo "Failed: ${failed_parts[*]}"
fi
if [[ -d "$backup" ]]; then
    echo "Your old configs are in $backup"
fi
if installed quickshell; then
    cat <<'EOF'

Next steps:
  1. Put pictures into ~/Pictures/Wallpapers
  2. matugen image <picture>       creates the colors
  3. quickshell                    starts the shell
  4. qs ipc call bar open          shows the bar
The setup of reminders and keybinds is described in the README.
EOF
fi
[[ ${#failed_parts[@]} -eq 0 ]]
