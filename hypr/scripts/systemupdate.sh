#!/bin/bash

SOUND_FILE_UPDATE="$HOME/.config/hypr/sounds/update.wav"
SOUND_FILE_ERROR="$HOME/.config/hypr/sounds/error.wav"
update_sign="$HOME/.config/hypr/icons/update.png"
done_sign="$HOME/.config/hypr/icons/done.png"
warning_sign="$HOME/.config/hypr/icons/warning.png"
error_sign="$HOME/.config/hypr/icons/error.png"
upd_script="$HOME/.config/hypr/scripts/pkgupdate.sh"

# notification functions
update_notification() {
    notify-send -i "$1" "$2" "$3"
    paplay "$SOUND_FILE_UPDATE"
}

error_notification() {
    notify-send -i "$1" "$2" "$3"
    paplay "$SOUND_FILE_ERROR"
}

scripts_dir="$HOME/.config/hypr/scripts"

check_update() {
    mode="$1"

    if [ -n "$(command -v pacman)" ]; then
        aurhlpr=$(command -v yay || command -v paru)
        
        # 2>/dev/null hides offline errors so Waybar doesn't crash
        aur=$(${aurhlpr} -Qua 2>/dev/null | wc -l)
        ofc=$(checkupdates 2>/dev/null | wc -l)
        upd=$(( ofc + aur ))

        if [ "$upd" -eq 0 ] ; then
            tooltip="  Packages are up to date"
            icon=" "
        else
            tooltip="󱓽 Official $ofc\n󱓾 AUR $aur\n\nPress CTRL + U to update"
            icon="<span foreground='red'><sup></sup></span> "
        fi

    elif [ -n "$(command -v dnf)" ]; then
        upd=$(dnf check-update -q 2>/dev/null | grep -vE 'Last metadata expiration|^$' | wc -l)
        
        if [ "$upd" -eq 0 ] ; then
            tooltip="  Packages are up to date"
            icon=" "
        else
            tooltip="󱓽 Updates Available: $upd\n\npress ctrl + u to update"
            icon="<span foreground='red'><sup></sup></span> "
        fi

    elif [ -n "$(command -v zypper)" ]; then
        upd=$(zypper lu --best-effort 2>/dev/null | grep -c 'v  |')
        
        if [ "$upd" -eq 0 ] ; then
            tooltip="  Packages are up to date"
            icon=" "
        else
            tooltip="󱓽 Updates Available: $upd\n\nPress CTRL + U to update"
            icon="<span foreground='red'><sup></sup></span> "
        fi
    fi

    if [ "$upd" -eq 0 ]; then
        class="updated"
    else
        class="update"
    fi


    # Output the correct JSON depending on the requested mode
    if [ "$mode" = "icon" ]; then
        echo "{\"text\":\"$icon\", \"tooltip\":\"$tooltip\", \"class\":\"$class\"}"
    else
        echo "{\"text\":\"$upd\", \"tooltip\":\"$tooltip\", \"class\":\"$class\"}"
    fi
}

package_update() {
    if [ -n "$(command -v pacman)" ]; then
        aurhlpr=$(command -v yay || command -v paru)
        kitty --title update sh -c "${upd_script}"
        
        sleep 1
        
        aur=$(${aurhlpr} -Qua 2>/dev/null | wc -l)
        ofc=$(checkupdates 2>/dev/null | wc -l)
        upd=$(( ofc + aur ))

        if [ "$upd" -eq 0 ]; then
            update_notification "$done_sign" "Done" "Packages have been updated"
        elif [ "$upd" -gt 0 ]; then
            error_notification "$warning_sign" "Warning!" "Some packages may have skipped"
        else
            error_notification "$error_sign" "Error!" "Sorry, could not update packages"
        fi

    elif [ -n "$(command -v dnf)" ]; then
        kitty --title update sh -c "${upd_script}"
        
        sleep 1
        upd=$(dnf check-update -q 2>/dev/null | grep -vE 'Last metadata expiration|^$' | wc -l)

        if [ "$upd" -eq 0 ]; then
            update_notification "$done_sign" "Done" "Packages have been updated"
        elif [ "$upd" -gt 0 ]; then
            error_notification "$warning_sign" "Warning!" "Some packages may have skipped"
        else
            error_notification "$error_sign" "Error!" "Sorry, could not update packages"
        fi

    elif [ -n "$(command -v zypper)" ]; then
        kitty --title update sh -c "${upd_script}"

        sleep 1
        upd=$(zypper lu --best-effort 2>/dev/null | grep -c 'v  |')

        if [ "$upd" -eq 0 ]; then
            update_notification "$done_sign" "Done" "Packages have been updated"
        elif [ "$upd" -gt 0 ]; then
            error_notification "$warning_sign" "Warning!" "Some packages may have skipped"
        else
            error_notification "$error_sign" "Error!" "Sorry, could not update packages"
        fi
    fi

    "$scripts_dir/waybar-reload.sh" --reload
}

case $1 in
    --check)
        check_update "text"
        ;;
    --check-icon)
        check_update "icon"
        ;;
    --update)
        package_update
        ;;
    *)
        echo "Invalid option. Use '--check', '--check-icon', or '--update'."
        ;;
esac