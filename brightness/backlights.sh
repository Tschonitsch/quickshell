#!/bin/sh
# backlights.sh
# Lists the screens that brightnessctl can dim, one "<connector> <device>" per
# line, e.g. "eDP-1 intel_backlight". The connector is "-" when the system does
# not say which screen a device belongs to. Nothing without brightnessctl.

# ---------- Setup ----------
command -v brightnessctl > /dev/null || exit 0
sys=${1:-/sys}      # other folder for tests
# ---------- Setup ----------

# ---------- Connector of a Path ----------
# ".../drm/card1/card1-eDP-1/..." -> "eDP-1"
connector() {
    printf '%s\n' "$1" | sed -nE 's|.*/card[0-9]+-([^/]+)(/.*)?$|\1|p'
}
# ---------- Connector of a Path ----------

# ---------- Devices ----------
for device in "$sys"/class/backlight/*; do
    [ -e "$device/max_brightness" ] || continue
    path=$(readlink -f "$device")
    parent=$(readlink -f "$device/device")
    name=$(connector "$path")
    [ -n "$name" ] || name=$(connector "$parent")

    # External monitors with the ddcci driver only name their I2C bus.
    if [ -z "$name" ]; then
        bus=$(printf '%s\n' "$path" | grep -oE '/i2c-[0-9]+/' | tail -n 1 | tr -d /)
        for link in "$sys"/class/drm/card*-*/ddc; do
            [ -n "$bus" ] && [ -e "$link" ] || continue
            [ "$(basename "$(readlink -f "$link")")" = "$bus" ] || continue
            name=$(connector "$(dirname "$link")")
        done
    fi

    printf '%s %s\n' "${name:--}" "$(basename "$device")"
done
# ---------- Devices ----------
