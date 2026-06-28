#!/bin/bash

CACHE_DIR="$HOME/.config/hypr/.cache"
value_file="$CACHE_DIR/.nightlight"
default=6500

mkdir -p "$CACHE_DIR"

if [[ ! -f "$value_file" ]]; then
    echo "$default" > "$value_file"
fi

value=$(cat "$value_file")

apply_temp() {
    echo "$1" > "$value_file"
    
    if [ "$1" -ne $default ]; then
        hyprsunset -t "$1" > /dev/null 2>&1 & disown
    else
        killall hyprsunset 2>/dev/null
    fi
}

# Handle arguments
case $1 in
    --night)
        apply_temp 3000
        ;;
    --def)
        apply_temp $default
        ;;
esac

echo "${value}K"