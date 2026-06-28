#!/bin/bash

scrDir="$HOME/.config/hypr/scripts"
cacheDir="$HOME/.config/hypr/.cache"
themeFile="$cacheDir/.theme"
wallCache="$cacheDir/.wallpaper"

theme=$(cat "$themeFile")
wallDir="$HOME/.config/hypr/Wallpapers/${theme}"

[[ ! -f "$wallCache" ]] && touch "$wallCache"

# Get the exact path of the currently active wallpaper (to avoid repeats)
current_wall=""
if [[ -L "$cacheDir/current_wallpaper.png" ]]; then
    current_wall=$(readlink -f "$cacheDir/current_wallpaper.png")
fi

# Safely get all images using native bash globbing
shopt -s nullglob nocaseglob
PICS=("$wallDir"/*.jpg "$wallDir"/*.jpeg "$wallDir"/*.png "$wallDir"/*.gif)
shopt -u nullglob nocaseglob

# If no images are found, notify the user but don't break
if [[ ${#PICS[@]} -eq 0 ]]; then
    notify-send -u critical "Wallpaper Error" "No wallpapers found in $wallDir"
    exit 1
fi

# Filter out the currently active wallpaper from the choices
AVAILABLE_PICS=()
for pic in "${PICS[@]}"; do
    if [[ "$(readlink -f "$pic")" != "$current_wall" ]]; then
        AVAILABLE_PICS+=("$pic")
    fi
done

# Safety fallback: if there's only 1 wallpaper in the folder, use it anyway
if [[ ${#AVAILABLE_PICS[@]} -eq 0 ]]; then
    AVAILABLE_PICS=("${PICS[@]}")
fi

# Pick a random wallpaper from the non-repeating list
wallpaper="${AVAILABLE_PICS[RANDOM % ${#AVAILABLE_PICS[@]}]}"


# --- Transition Config ---
# Specify only the smooth transitions (no instant flashes)
# Weighted transitions: sweeps and waves appear 86s% of the time, circles 14%
TRANSITION_TYPES=(
    "wipe" "wipe" "wipe"
    "wave" "wave" "wave" "wave" "wave" "wave" "wave" "wave" "wave"
    "grow" "outer"
)
TYPE="${TRANSITION_TYPES[RANDOM % ${#TRANSITION_TYPES[@]}]}"

# Generate a random angle (0-360 degrees) so sweeps and waves come from different directions
ANGLE=$((RANDOM % 360))

FPS=60
DURATION=1.5  # Slightly increased to 1.5s to make sweeps/waves look smoother
BEZIER=".43,1.19,1,.4"
AWWW_PARAMS="--transition-fps $FPS --transition-type $TYPE --transition-duration $DURATION --transition-bezier $BEZIER --transition-angle $ANGLE"


if command -v awww &> /dev/null; then
    ENGINE=awww
elif command -v swww &> /dev/null; then
    ENGINE=swww
else
    notify-send -u critical "Wallpaper Error" "Neither awww nor swww is installed or in PATH."
    ENGINE=""
fi

notify-send -i "$wallpaper" "Changing wallpaper" -t 1500

# Only run the wallpaper engine if we actually found one
if [[ -n "$ENGINE" ]]; then
    ${ENGINE} img "$wallpaper" $AWWW_PARAMS
fi

# Update caches
ln -sf "$wallpaper" "$cacheDir/current_wallpaper.png"

baseName="$(basename "$wallpaper")"
wallName="${baseName%.*}"
echo "$wallName" > "$wallCache"

sleep 0.5
"$scrDir/wallcache.sh"
# "$scrDir/themes.sh"