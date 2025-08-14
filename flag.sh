#!/usr/bin/env bash
# --- inputs/colors ---
EMBLEM_SVG="ethica-emblem.svg"
OUTPUT="flag-ethica.png"
GOLD="#FFCC00"; BLACK="#000000"; WHITE="#FFFFFF"
FIELD=$BLACK; FLY=$GOLD
EMBLEM_BACK=$GOLD          # hex fill
EMBLEM_STROKE=$GOLD        # hex outline + emblem color
EMBLEM_COLOR=$BLACK        # hex outline + emblem color

# --- size / geometry ---
AR='sqrt(3)/1'
W=2400
H=$(echo "$W / ($AR)" | bc -l|cut -f1 -d'.')      # √3:1 flag
echo aspect ratio: $AR
echo ${W}x${H}
CX=$((W/2)); CY=$((H/2))
R=$((H/4))                  # hex vertex radius
# across-flats half-width for pointy-top hex: sin(60°)=√3/2
A=$(printf "%.0f" "$(echo "sqrt(3)/2*$R" | bc -l)")

# pointy-top hex vertices (top → clockwise)
X1=$CX;           Y1=$((CY - R))
X2=$((CX + A));   Y2=$((CY - R/2))
X3=$((CX + A));   Y3=$((CY + R/2))
X4=$CX;           Y4=$((CY + R))
X5=$((CX - A));   Y5=$((CY + R/2))
X6=$((CX - A));   Y6=$((CY - R/2))

# --- base flag (gold upper-right triangle) ---
echo Creating base flag
magick -size ${W}x${H} canvas:"$FIELD" \
  -fill "$FLY" -draw "polygon 0,0  $W,0  $W,$H" \
  -fill "$EMBLEM_BACK" -draw "polygon $X1,$Y1 $X2,$Y2 $X3,$Y3 $X4,$Y4 $X5,$Y5 $X6,$Y6" \
  -stroke "$EMBLEM_STROKE" -strokewidth $((R/18)) -fill none \
  -draw "polygon $X1,$Y1 $X2,$Y2 $X3,$Y3 $X4,$Y4 $X5,$Y5 $X6,$Y6" \
  flags-base.png

# --- emblem: render SVG → single color PNG, trim, fit to inner hex box ---
# inner hex box with margin so emblem doesn't touch edges
M=$((R/64))                              # tweak this for more/less breathing room
HEX_W=$(( 2*A - 2*M ))
HEX_H=$(( 2*R - 2*M ))
echo Rasterizing emblem
# rasterize SVG very large, colorize, trim transparent padding
magick -background none -density 2048 "$EMBLEM_SVG" PNG32:emblem-raster.png
magick emblem-raster.png -alpha on -channel RGB -fill "$EMBLEM_COLOR" -colorize 100 +channel \
  -trim +repage PNG32:emblem-color.png

echo Resizing rasterized emblem
# fit emblem into inner box (preserve AR, never upscale)
magick emblem-color.png -resize ${HEX_W}x${HEX_H}\> PNG32:emblem-fit.png

echo placing the emblem
# optional micro-nudge if the hand feels bottom-heavy; set to 0 if not needed
SHIFT_Y=0 #$((R/6))   # pixels; negative moves up
magick flags-base.png emblem-fit.png -gravity center -geometry +0+${SHIFT_Y} -composite "$OUTPUT"

echo "Done: $OUTPUT"
