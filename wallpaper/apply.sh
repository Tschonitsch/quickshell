#!/usr/bin/env bash
# apply.sh
# Sets the wallpaper on all monitors and regenerates the color scheme.
#
#   apply.sh <image> [matugen scheme] [dark|light]
#
# With an empty image, the wallpaper stays and only its colors are regenerated.

# ---------- Arguments ----------
set -uo pipefail

image="${1-}"
scheme="${2:-scheme-neutral}"
mode="${3:-dark}"
# ---------- Arguments ----------

# ---------- Wallpaper ----------
if [[ -n "$image" ]]; then
    [[ -f "$image" ]] || { echo "apply.sh: not a file: $image" >&2; exit 1; }
    awww img --transition-type none "$image" || exit 1
else
    # The first monitor counts, all of them show the same wallpaper.
    image="$(awww query | sed -n 's/^.*displaying: image: //p' | sed -n 1p)"
    [[ -f "$image" ]] || { echo "apply.sh: no current wallpaper found" >&2; exit 1; }
fi
# ---------- Wallpaper ----------

# ---------- Colors ----------
# One run at a time. If several choices were made quickly, only the colors of
# the last one are generated. Quickshell picks up its colors.json live.
state="${XDG_RUNTIME_DIR:-/tmp}/quickshell-wallpaper"
choice="$image"$'\n'"$scheme"$'\n'"$mode"
printf '%s\n' "$choice" > "$state.latest"
exec 9> "$state.lock"
flock 9
[[ "$(< "$state.latest")" == "$choice" ]] || exit 0
# The light theme is a little darker than usual, so its background is not white.
# This does not change the dark one.
matugen image --type "$scheme" --mode "$mode" --prefer darkness \
    --lightness-light -0.08 "$image" 9>&-
# ---------- Colors ----------
