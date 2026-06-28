#!/bin/bash
# Arguments passed by the portal:
multiple="$1"
directory="$2"
save="$3"
path="$4"
out="$5"

# Launch Yazi inside Kitty. 
# --chooser-file tells Yazi to write your selection to the portal's requested output file.
kitty --class yazi-picker -e yazi --chooser-file="$out" "$path"
