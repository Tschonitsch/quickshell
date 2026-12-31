#!/usr/bin/env bash
# install.sh
# Installs this Quickshell config and, if wanted, the Hyprland, Matugen and Kitty
# config that go with it. Every part is asked for on its own, and nothing happens
# before the summary is confirmed. Nothing is deleted: what is already there is
# moved to ~/.config/backup-<date>/ first.

# ---------- Options ----------
set -euo pipefail
# ---------- Options ----------

# ---------- Paths ----------
github="https://github.com/Tschonitsch"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
backup="$config/backup-$(date +%Y%m%d-%H%M%S)"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
done_parts=()
failed_parts=()
# ---------- Paths ----------

# ---------- Package Lists ----------
needed=(hyprland quickshell matugen awww imagemagick python calcurse networkmanager
    bluez bluez-utils upower pipewire-audio wireplumber libnotify polkit hyprpolkitagent iproute2
    iputils procps-ng ttf-jetbrains-mono-nerd git)
optional=(hyprsunset power-profiles-daemon ddcutil brightnessctl fastfetch github-cli
    kitty rmpc mpc ffmpeg lua hyprpicker wl-clipboard kdeconnect zenity sshfs scrcpy)
# ---------- Package Lists ----------

# ---------- Look ----------
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    bold=$'\e[1m' dim=$'\e[2m' off=$'\e[0m'
    accent=$'\e[36m' good=$'\e[32m' warn=$'\e[33m'
else
    bold="" dim="" off="" accent="" good="" warn=""
fi

line() {
    printf '%s──────────────────────────────────────────────────────%s\n' "$dim" "$off"
}

header() {
    if [[ -t 1 ]]; then clear; fi
    printf '\n  %s%s▍ Quickshell Setup%s\n' "$bold" "$accent" "$off"
    line
}

# Title and grey explanation of a question
question() {
    printf '  %s%s%s\n  %s%s%s\n\n' "$bold" "$1" "$off" "$dim" "$2" "$off"
}

note() {
    printf '    %s%s%s\n' "$dim" "$1" "$off"
}

success() {
    printf '  %s✓%s %s\n' "$good" "$off" "$1"
}

problem() {
    printf '  %s✗ %s%s\n' "$warn" "$1" "$off"
}

# Runs a command and turns a spinner until it is finished.
spin() {
    local label="$1" pid frames="⠋⠙⠹⠸⠼⠴⠦⠧" i=0 result=0
    shift
    if [[ ! -t 1 ]]; then
        "$@"
        return
    fi
    "$@" &
    pid=$!
    while kill -0 "$pid" 2> /dev/null; do
        printf '\r  %s%s%s %s' "$accent" "${frames:i++%8:1}" "$off" "$label"
        sleep 0.08
    done
    wait "$pid" || result=$?
    printf '\r\e[K'
    return "$result"
}
# ---------- Look ----------

# ---------- Questions ----------
# Yes or no with one key. Just Enter means no.
ask() {
    local key=""
    printf '  %s %s[y/N]%s ' "$1" "$dim" "$off"
    read -r -n 1 key || true
    [[ -t 0 && -z "$key" ]] || printf '\n'
    [[ "$key" == [yYjJ] ]]
}
# ---------- Questions ----------

# ---------- Backup ----------
# Moves a folder or file of the config into the backup folder.
keep() {
    local name="$1"
    [[ -e "$config/$name" || -L "$config/$name" ]] || return 0
    mkdir -p "$backup"
    mv "$config/$name" "$backup/$name"
    note "Old $name moved to the backup"
}
# ---------- Backup ----------

# ---------- Install ----------
# Downloads first and only then moves the old folder away, so a failed download
# leaves everything as it was.
install_part() {
    local name="$1" source="$2" temp
    if [[ -d "$config/$name" && "$(cd "$config/$name" && pwd -P)" == "$here" ]]; then
        note "$name is the folder this script runs from, left as it is"
        done_parts+=("$name")
        return
    fi
    temp="$(mktemp -d "$config/.install-XXXXXX")"
    if ! spin "Downloading $name" git clone --quiet "$source" "$temp/$name"; then
        problem "Could not download $name, nothing changed"
        rm -rf "${temp:?}"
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
    success "$name"
    done_parts+=("$name")
}

installed() {
    [[ " ${done_parts[*]-} " == *" $1 "* ]]
}
# ---------- Install ----------

# ---------- Only the Colors of the Shell ----------
# For those who keep their own Matugen config: adds the one template the shell
# needs. The old config is copied to the backup folder first.
add_template() {
    local file="$config/matugen/config.toml"
    if [[ -f "$file" ]] && grep -q '^\[templates\.quickshell\]' "$file"; then
        note "Your Matugen config already has the color template"
        return
    fi
    if [[ -e "$config/matugen" ]]; then
        mkdir -p "$backup"
        cp -a "$config/matugen" "$backup/matugen"
        note "Copy of your Matugen config is in the backup"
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
    success "Color template"
}
# ---------- Only the Colors of the Shell ----------

# ---------- Start ----------
if [[ $EUID -eq 0 ]]; then
    echo "Run this as your own user, not as root." >&2
    exit 1
fi
if ! command -v git > /dev/null; then
    echo "git is needed: sudo pacman -S git" >&2
    exit 1
fi
# ---------- Start ----------

# ---------- Parts ----------
ids=(quickshell hypr matugen kitty)
titles=("Quickshell" "Hyprland" "Matugen" "Kitty")
texts=("The shell: bar, panels, lock screen, settings"
    "Made for the author's PC: check monitors and keyboard after"
    "Colors from the wallpaper, also for other programs"
    "Terminal config")
chosen=(0 0 0 0)
template=0 packages=0 extras=0 service=0

count=${#ids[@]}
for i in "${!ids[@]}"; do
    header
    printf '\n  '
    for j in "${!ids[@]}"; do
        if (( j < i )); then printf '%s●%s ' "$good" "$off"
        elif (( j == i )); then printf '%s●%s ' "$accent" "$off"
        else printf '%s○%s ' "$dim" "$off"; fi
    done
    printf ' %s%d of %d%s\n\n' "$dim" $((i + 1)) "$count" "$off"
    question "${titles[i]}" "${texts[i]}"
    if [[ -e "$config/${ids[i]}" ]]; then
        printf '  %s! You have one already. It is moved to a backup.%s\n\n' "$warn" "$off"
    fi
    if ask "Install it?"; then
        chosen[i]=1
    fi
done

if (( chosen[0] && ! chosen[2] )); then
    header
    printf '\n'
    question "Colors" "Without this template the colors of the shell never change"
    if ask "Add it to your Matugen config?"; then template=1; fi
fi

if command -v pacman > /dev/null; then
    header
    printf '\n'
    question "Packages" "With pacman, asks for your password"
    if ask "Install the needed packages?"; then packages=1; fi
    if ask "Also the optional ones (night light, power plans, brightness, ...)?"; then
        extras=1
        if ask "Turn on the service for the power plans?"; then service=1; fi
    fi
fi
# ---------- Parts ----------

# ---------- Summary ----------
# row <chosen> <title> <text if chosen> <text if not>
row() {
    if (( $1 )); then
        printf '  %s✓%s %-15s %s%s%s\n' "$good" "$off" "$2" "$dim" "$3" "$off"
    else
        printf '  %s· %-15s %s%s\n' "$dim" "$2" "$4" "$off"
    fi
}

header
printf '\n  %sThis will happen%s\n\n' "$bold" "$off"
for i in "${!ids[@]}"; do
    info="new"
    if [[ -e "$config/${ids[i]}" ]]; then info="old one goes to the backup"; fi
    row "${chosen[i]}" "${titles[i]}" "$info" "left as it is"
done
if (( template )); then row 1 "Color template" "added to your Matugen config" ""; fi
row "$packages" "Packages" "needed ones" "none"
if (( extras )); then row 1 "Optional" "with pacman" ""; fi
if (( service )); then row 1 "Power plans" "service turned on" ""; fi
printf '\n'
line

if (( chosen[0] + chosen[1] + chosen[2] + chosen[3] + template + packages + extras == 0 )); then
    printf '\n  Nothing chosen.\n\n'
    exit 0
fi
if ! ask "Start now?"; then
    printf '\n  Cancelled, nothing was changed.\n\n'
    exit 0
fi
printf '\n'
# ---------- Summary ----------

# ---------- Work ----------
mkdir -p "$config"
if (( chosen[0] )); then
    if [[ -f "$here/shell.qml" && -d "$here/.git" ]]; then
        install_part quickshell "$here"
    else
        install_part quickshell "$github/quickshell.git"
    fi
fi
for i in 1 2 3; do
    if (( chosen[i] )); then
        install_part "${ids[i]}" "$github/${ids[i]}.git"
    fi
done
# Not if the download of the shell failed.
if (( template )) && installed quickshell; then
    add_template
fi

if (( packages )); then
    printf '\n  %sNeeded packages%s\n' "$bold" "$off"
    if ! sudo pacman -S --needed "${needed[@]}"; then
        problem "Packages were not installed"
        failed_parts+=(packages)
    fi
fi
if (( extras )); then
    printf '\n  %sOptional packages%s\n' "$bold" "$off"
    if ! sudo pacman -S --needed "${optional[@]}"; then
        problem "Packages were not installed"
        failed_parts+=(optional-packages)
    elif (( service )) && ! sudo systemctl enable --now power-profiles-daemon; then
        problem "Service not started"
        failed_parts+=(service)
    fi
fi
# ---------- Work ----------

# ---------- Result ----------
printf '\n'
line
if [[ ${#failed_parts[@]} -gt 0 ]]; then
    printf '\n  %s%sFinished with problems:%s %s\n' "$bold" "$warn" "$off" "${failed_parts[*]}"
else
    printf '\n  %s%sDone.%s\n' "$bold" "$good" "$off"
fi
if [[ -d "$backup" ]]; then
    printf '  %sYour old configs are in %s%s\n' "$dim" "$backup" "$off"
fi
if installed quickshell; then
    cat <<EOF

  ${bold}Next steps${off}
    1. Put pictures into ~/Pictures/Wallpapers
    2. matugen image <picture>       creates the colors
    3. quickshell                    starts the shell
    4. qs ipc call bar open          shows the bar
  The setup of reminders and keybinds is described in the README.
EOF
fi
printf '\n'
[[ ${#failed_parts[@]} -eq 0 ]]
# ---------- Result ----------
