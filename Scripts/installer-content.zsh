#!/bin/zsh
set -eu
cd "${0:A:h:h}"
mount=$1
art=$2
app='dist/Hi Skydive.app'
mkdir "$mount/.background"
ditto --norsrc --noqtn "$app" "$mount/Hi Skydive.app"
ln -s /Applications "$mount/Applications"
sips -s format tiff Assets/Installer.svg --out "$art/background@2x.tiff" >/dev/null
sips -z 460 720 "$art/background@2x.tiff" --out "$art/background.tiff" >/dev/null
tiffutil -cathidpicheck "$art/background.tiff" "$art/background@2x.tiff" -out "$mount/.background/Installer.tiff"
osascript Scripts/installer-layout.applescript "${mount:t}"
cp "$app/Contents/Resources/AppIcon.icns" "$mount/.VolumeIcon.icns"
SetFile -a C "$mount"
test -s "$mount/.VolumeIcon.icns"
