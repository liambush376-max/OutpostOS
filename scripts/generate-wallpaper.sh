#!/usr/bin/env bash
# Generate OutpostOS dark geometric wallpaper PNGs into the target directory.
set -euo pipefail

OUT_DIR="${1:?usage: generate-wallpaper.sh <outdir>}"
mkdir -p "$OUT_DIR"

SVG="$OUT_DIR/outpost-pattern.svg"
PNG="$OUT_DIR/outpost-pattern.png"
PNG_2K="$OUT_DIR/outpost-pattern-2k.png"

# Dark charcoal field with teal hex lattice + subtle diagonal grid.
cat > "$SVG" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#0b0f14"/>
      <stop offset="55%" stop-color="#121820"/>
      <stop offset="100%" stop-color="#0a1018"/>
    </linearGradient>
    <pattern id="hex" width="64" height="55.425" patternUnits="userSpaceOnUse">
      <path d="M32 0 L64 18.475 L64 36.95 L32 55.425 L0 36.95 L0 18.475 Z"
            fill="none" stroke="#1f6f6a" stroke-width="1.15" opacity="0.55"/>
      <circle cx="32" cy="27.7" r="1.6" fill="#2dd4bf" opacity="0.35"/>
    </pattern>
    <pattern id="grid" width="48" height="48" patternUnits="userSpaceOnUse">
      <path d="M48 0 H0 V48" fill="none" stroke="#243041" stroke-width="1" opacity="0.45"/>
    </pattern>
    <radialGradient id="glow" cx="70%" cy="28%" r="45%">
      <stop offset="0%" stop-color="#134e4a" stop-opacity="0.55"/>
      <stop offset="100%" stop-color="#0b0f14" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <rect width="1920" height="1080" fill="url(#bg)"/>
  <rect width="1920" height="1080" fill="url(#glow)"/>
  <rect width="1920" height="1080" fill="url(#grid)"/>
  <rect width="1920" height="1080" fill="url(#hex)"/>
  <text x="96" y="980" font-family="DejaVu Sans, sans-serif" font-size="42"
        fill="#94a3b8" opacity="0.55" letter-spacing="6">OUTPOST</text>
</svg>
EOF

if command -v magick >/dev/null 2>&1; then
  magick -background none "$SVG" -resize 1920x1080 "$PNG"
  magick -background none "$SVG" -resize 2560x1440 "$PNG_2K"
elif command -v convert >/dev/null 2>&1; then
  convert -background none "$SVG" -resize 1920x1080 "$PNG"
  convert -background none "$SVG" -resize 2560x1440 "$PNG_2K"
elif command -v inkscape >/dev/null 2>&1; then
  inkscape "$SVG" --export-type=png --export-filename="$PNG" -w 1920 -h 1080
  inkscape "$SVG" --export-type=png --export-filename="$PNG_2K" -w 2560 -h 1440
else
  echo "warning: no ImageMagick/Inkscape — leaving SVG only" >&2
fi

# XFCE / LightDM look for a default image named consistently.
if [[ -f "$PNG" ]]; then
  cp -f "$PNG" "$OUT_DIR/outpost-default.png"
fi

cat > "$OUT_DIR/outpostos.xml" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE wallpapers SYSTEM "gnome-wp-list.dtd">
<wallpapers>
  <wallpaper deleted="false">
    <name>Outpost Pattern</name>
    <filename>/usr/share/backgrounds/outpostos/outpost-pattern.png</filename>
    <options>zoom</options>
    <shade_type>solid</shade_type>
    <pcolor>#0b0f14</pcolor>
    <scolor>#0b0f14</scolor>
  </wallpaper>
</wallpapers>
EOF

echo "Wallpaper assets written to $OUT_DIR"
