#!/bin/zsh
set -eu
cd "${0:A:h:h}"
dir=".build/AppIcon.iconset"
mkdir -p "$dir"
for size in 16 32 128 256 512; do
    for scale in 1 2; do
        px=$((size * scale))
        suffix=""
        if [[ $scale == 2 ]]; then suffix="@2x"; fi
        /usr/bin/sips --resampleHeightWidth "$px" "$px" Assets/AppIcon.png \
            --out "$dir/icon_${size}x${size}${suffix}.png" >/dev/null
    done
done
/usr/bin/iconutil --convert icns --output .build/AppIcon.icns "$dir"
