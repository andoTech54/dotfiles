#!/usr/bin/env bash
export PATH="/usr/bin:/bin:$PATH"

# Parse folder path from config and expand tilde if present
FOLDER_RAW=$(grep -E '^folder =' "$HOME/.config/waypaper/config.ini" | cut -d'=' -f2 | xargs)
FOLDER="${FOLDER_RAW/#\~/$HOME}"

# Get current wallpaper path
CURRENT=$(awww query | head -n 1 | awk '{print $NF}')

# Find all valid wallpaper files into an array
mapfile -t FILES < <(find "$FOLDER" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort)

if [[ ${#FILES[@]} -eq 0 ]]; then
    exit 1
fi

# Function to apply wallpaper wiping from Top-Right down to Bottom-Left
apply_wallpaper() {
    local img="$1"
    awww img "$img" \
        --transition-type wipe \
        --transition-angle 315 \
        --transition-step 90 \
        --transition-fps 60
}

# Find current index and change to previous
for i in "${!FILES[@]}"; do
    if [[ "${FILES[$i]}" == "$CURRENT" ]]; then
        PREV_INDEX=$(( (i - 1 + ${#FILES[@]}) % ${#FILES[@]} ))
        apply_wallpaper "${FILES[$PREV_INDEX]}"
        exit 0
    fi
done

# Fallback if current image is not in array
apply_wallpaper "${FILES[-1]}"