#!/usr/bin/env bash
# index.sh
# Lists all wallpapers with a thumbnail and their main color. Results are
# cached, so only new or changed images are analyzed.
#
#   index.sh <wallpaper folder> <cache folder>
#
# Prints one line per image, tab separated:
#   path  thumbnail  color group  lightness (0-1)  main color (hex)

# ---------- Options ----------
set -uo pipefail
export LC_ALL=C.UTF-8
# ---------- Options ----------

# ---------- Color Detection ----------
# Reads raw RGB pixels and converts each one to OKLCH, a color space modelled
# on human vision: lightness, chroma (how colorful) and hue (angle on the color
# wheel). Every pixel votes for the group of its hue; vivid pixels count more.
# Gray, black and white therefore barely count, and a small bright subject can
# outweigh a large dull background.
detect_color() {
    od -An -v -tu1 -w3 | LC_ALL=C awk '
        function linear(v) {
            v /= 255
            return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ^ 2.4
        }
        function group(hue) {
            if (hue < 10 || hue >= 340) return "pink"
            if (hue < 41)  return "red"
            if (hue < 78)  return "orange"
            if (hue < 115) return "yellow"
            if (hue < 165) return "green"
            if (hue < 225) return "cyan"
            if (hue < 285) return "blue"
            return "purple"
        }
        BEGIN { for (i = 0; i < 256; i++) lin[i] = linear(i) }
        {
            r = lin[$1]; g = lin[$2]; b = lin[$3]
            l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
            m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
            s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
            light = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
            x = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
            y = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
            chroma = sqrt(x * x + y * y)

            count++; sumLight += light; sumSquares += chroma * chroma
            red["gray"] += $1; green["gray"] += $2; blue["gray"] += $3; weight["gray"]++
            if (chroma < 0.02) next

            hue = atan2(y, x) * 57.29577951
            if (hue < 0) hue += 360
            name = group(hue)
            vote = chroma ^ 1.5
            votes[name] += vote
            red[name] += $1 * vote; green[name] += $2 * vote; blue[name] += $3 * vote
            weight[name] += vote
        }
        END {
            if (count == 0) exit 1
            best = "gray"
            # Root mean square, so a small but vivid subject is enough to not be gray
            if (sqrt(sumSquares / count) >= 0.022)
                for (name in votes)
                    if (best == "gray" || votes[name] > votes[best]) best = name
            printf "%s\t%.3f\t#%02x%02x%02x\n", best, sumLight / count,
                red[best] / weight[best], green[best] / weight[best], blue[best] / weight[best]
        }'
}
# ---------- Color Detection ----------

# ---------- Analyze One Image ----------
# Reads the image once, writes the thumbnail and analyzes a 64x64 version.
analyze() {
    local image="$1" thumb="$2" info="$2.info" temp="$2.$$.tmp" color
    if color=$(magick "${image}[0]" -auto-orient -background black -flatten \
            -thumbnail 'x640>' -strip -quality 88 +write "jpg:$temp" \
            -scale '64x64!' -colorspace sRGB -type TrueColor -depth 8 rgb:- | detect_color); then
        mv -- "$temp" "$thumb"
        printf '%s\n' "$color" > "$info"
        printf '%s\t%s\t%s\n' "$image" "$thumb" "$color"
    else
        rm -f -- "$temp"
        echo "index.sh: cannot read $image" >&2
    fi
}

if [[ "${1:-}" == "--analyze" ]]; then
    analyze "$2" "$3"
    exit 0
fi
# ---------- Analyze One Image ----------

# ---------- List All Images ----------
folder="${1:?wallpaper folder missing}"
cache="${2:?cache folder missing}"
folder="${folder%/}"
[[ -d "$folder" ]] || { echo "index.sh: no such folder: $folder" >&2; exit 1; }
mkdir -p -- "$cache"
# Leftovers of an interrupted run
find "$cache" -maxdepth 1 -name '*.tmp' -mmin +5 -delete

missing=()
while IFS= read -r -d '' path; do
    # The subfolder is part of the name, so equal file names do not collide.
    thumb="$cache/${path//\//__}.jpg"
    if [[ -s "$thumb.info" && -f "$thumb" && ! "$folder/$path" -nt "$thumb.info" ]]; then
        IFS= read -r color < "$thumb.info"
        printf '%s\t%s\t%s\n' "$folder/$path" "$thumb" "$color"
    else
        missing+=("$folder/$path" "$thumb")
    fi
done < <(find "$folder" -type f \( -iname '*.jpg' -o -iname '*.jpeg' \
    -o -iname '*.png' -o -iname '*.webp' \) -printf '%P\0' | sort -z)
# ---------- List All Images ----------

# ---------- Analyze Missing Images ----------
if (( ${#missing[@]} > 0 )); then
    export MAGICK_THREAD_LIMIT=1
    printf '%s\0' "${missing[@]}" \
        | xargs -0 -n 2 -P "$(nproc)" bash "${BASH_SOURCE[0]}" --analyze
fi
# ---------- Analyze Missing Images ----------
