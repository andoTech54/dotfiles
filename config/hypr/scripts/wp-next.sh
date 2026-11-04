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

# Define the 4 corners in order (X,Y pixel offsets for swww grow effect)
CORNERS=("0,0" "0,100" "100,0" "100,100")
STATE_FILE="/tmp/awww_corner_state"

# Read current corner index, default to 0
INDEX=0
if [[ -f "$STATE_FILE" ]]; then
    INDEX=$(cat "$STATE_FILE")
fi

# Pick the current corner coordinates
POS="${CORNERS[$INDEX]}"

# Increment and save next corner index for the next run (0 -> 1 -> 2 -> 3 -> 0)
NEXT_CORNER_INDEX=$(( (INDEX + 1) % ${#CORNERS[@]} ))
echo "$NEXT_CORNER_INDEX" > "$STATE_FILE"

# Function to apply wallpaper with alternating corner grow animation
apply_wallpaper() {
    local img="$1"
    awww img "$img" \
        --transition-type grow \
        --transition-pos "$POS" \
        --transition-step 90 \
        --transition-fps 60
}

# Find current index and change to next
for i in "${!FILES[@]}"; do
    if [[ "${FILES[$i]}" == "$CURRENT" ]]; then
        NEXT_INDEX=$(( (i + 1) % ${#FILES[@]} ))
        apply_wallpaper "${FILES[$NEXT_INDEX]}"
        exit 0
    fi
done

# Fallback if current image is not in array
apply_wallpaper "${FILES[0]}"
