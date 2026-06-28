#!/bin/bash

case $1 in
    --poweroff)
        "$HOME/.config/hypr/scripts/uptime.sh"
        "$HOME/.config/hypr/scripts/notification.sh" logout
        systemctl poweroff --now
        ;;
    --reboot)
        "$HOME/.config/hypr/scripts/uptime.sh"
        "$HOME/.config/hypr/scripts/notification.sh" logout
        systemctl reboot --now
        ;;
    --logout)
        "$HOME/.config/hypr/scripts/uptime.sh"
        "$HOME/.config/hypr/scripts/notification.sh" logout
        hyprctl dispatch exit 1
        ;;
    --suspend)
        "$HOME/.config/hypr/scripts/uptime.sh"
        "$HOME/.config/hypr/scripts/notification.sh" suspend
        if ! pidof hyprlock > /dev/null; then
            hyprlock &
        fi
        sleep 1 && systemctl suspend
        ;;
    --lock)
        hyprlock
        ;;
esac