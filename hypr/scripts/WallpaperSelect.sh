#!/bin/bash

scriDir="$HOME/.config/hypr/scripts"
cache_dir="$HOME/.config/hypr/.cache"
wallCache="$cache_dir/.wallpaper"
theme=$(cat "$HOME/.config/hypr/.cache/.theme")
wallDIR="$HOME/.config/hypr/Wallpapers/${theme}"
dynamicPreview="$cache_dir/random-preview.png"

[[ ! -f "$wallCache" ]] && touch "$wallCache"

# Transition config
FPS=60
TYPE="random"
DURATION=1
BEZIER=".43,1.19,1,.4"
AWWW_PARAMS="--transition-fps $FPS --transition-type $TYPE --transition-duration $DURATION"

if command -v awww &> /dev/null; then
    ENGINE=awww
elif command -v swww &> /dev/null; then
    ENGINE=swww
fi


# Retrieve image files
PICS=($(ls "${wallDIR}" | grep -E ".jpg$|.jpeg$|.png$|.gif$"))
RANDOM_PIC="${PICS[$((RANDOM % ${#PICS[@]}))]}"
RANDOM_PIC_NAME="Random"
# RANDOM_PIC_NAME="${#PICS[@]}. random"

# Rofi command ( style )
rofi_command1="rofi -show -dmenu -config ~/.config/rofi/themes/rofi-wall.rasi"
rofi_command2="rofi -show -dmenu -config ~/.config/rofi/themes/rofi-wall-2.rasi"

N_VARIATIONS=8
collage_cache_dir="$cache_dir/random_collages"
mkdir -p "$collage_cache_dir"

generate_collages() {
    local collage_cache_dir="$cache_dir/random_collages"
    mkdir -p "$collage_cache_dir"
    local cmd="magick"
    command -v magick &>/dev/null || cmd="convert"

    for i in "${!PICS[@]}"; do
        local base="${wallDIR}/${PICS[$i]}"
        local output="$collage_cache_dir/preview_$i.png"
        
        # 1. Define 4 random images
        local overlays=()
        for idx in $(shuf -i 0-$(( ${#PICS[@]} - 1 )) -n 4); do
            overlays+=("${wallDIR}/${PICS[$idx]}")
        done

        # 2. Build the command
        # Sizes increased and geometry shifted to cover more of the 200x180 base
        $cmd "$base" -resize 192x108^ -gravity center -extent 192x108 \
            \( "${overlays[0]}" -resize 90x90^ -gravity center -extent 90x90 \
               \( -size 90x90 xc:none -fill white -draw "circle 45,45 45,0" \) \
               -compose copy_opacity -composite \) -compose over -geometry -50-30 -composite \
            \( "${overlays[1]}" -resize 100x100^ -gravity center -extent 100x100 \
               \( -size 100x100 xc:none -fill white -draw "circle 50,50 50,0" \) \
               -compose copy_opacity -composite \) -compose over -geometry -20+50 -composite \
            \( "${overlays[2]}" -resize 80x80^ -gravity center -extent 80x80 \
               \( -size 80x80 xc:none -fill white -draw "circle 40,40 40,0" \) \
               -compose copy_opacity -composite \) -compose over -geometry +15-10 -composite \
            \( "${overlays[3]}" -resize 120x120^ -gravity center -extent 120x120 \
               \( -size 120x120 xc:none -fill white -draw "circle 60,60 60,0" \) \
               -compose copy_opacity -composite \) -compose over -geometry +70+55 -composite \
            "$output"
    done
}

# --- 2. Menu Logic ---
menu() {
    local collage_cache_dir="$cache_dir/random_collages"
    
    # Only generate if folder is empty or hash changed
    local hash_file="$cache_dir/.wallpaper_hash"
    local current_hash=$(ls -lR --time-style=+%s "$wallDIR" | md5sum | cut -d' ' -f1)
    
    if [[ ! -f "$hash_file" ]] || [[ "$(cat "$hash_file")" != "$current_hash" ]] || [[ ! "$(ls -A "$collage_cache_dir")" ]]; then
        generate_collages
        echo "$current_hash" > "$hash_file"
    fi

    # Render standard options
    for i in "${!PICS[@]}"; do
        if [[ -z $(echo "${PICS[$i]}" | grep .gif$) ]]; then
            printf "$(echo "${PICS[$i]}" | cut -d. -f1)\x00icon\x1f${wallDIR}/${PICS[$i]}\n"
        else
            printf "${PICS[$i]}\n"
        fi
    done

    # Render random with one of our pre-generated circular collages
    local random_var=$(ls "$collage_cache_dir"/*.png | shuf -n 1)
    printf "${RANDOM_PIC_NAME}\x00icon\x1f${random_var}\n"
}

case $1 in
    thm1)
        choice=$(menu | ${rofi_command1})
        ;;
    thm2)
        choice=$(menu | ${rofi_command2})
        ;;
esac

# No choice case
if [[ -z $choice ]]; then
  exit 0
fi

# Random choice case
if [ "$choice" = "$RANDOM_PIC_NAME" ]; then
    ${ENGINE} img "${wallDIR}/${RANDOM_PIC}" $AWWW_PARAMS
  exit 0
fi

# Find the index of the selected file
pic_index=-1
for i in "${!PICS[@]}"; do
  filename=$(basename "${PICS[$i]}")
  if [[ "$filename" == "$choice"* ]]; then
    pic_index=$i
    break
  fi
done

if [[ $pic_index -ne -1 ]]; then
    notify-send -i "${wallDIR}/${PICS[$pic_index]}" "Changing wallpaper" -t 1500
    ${ENGINE} img "${wallDIR}/${PICS[$pic_index]}" $AWWW_PARAMS

    ln -sf "${wallDIR}/${PICS[$pic_index]}" "$cache_dir/current_wallpaper.png"
    basename="$(basename "${wallDIR}/${PICS[$pic_index]}")"
    wallName="${basename%.*}"
    echo "$wallName" > "$wallCache"

else
    echo "Image not found."
    exit 1
fi

sleep 0.5
"$scriDir/wallcache.sh"
"$scriDir/themes.sh"
