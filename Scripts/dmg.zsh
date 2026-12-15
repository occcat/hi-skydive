#!/bin/zsh
# Build a signed, read-only Finder installer without modifying the installed app.
set -eu
cd "${0:A:h:h}"
source Scripts/config.zsh
require_developer_id
BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw -o - Config/Info.plist)
app="$PWD/dist/Hi Skydive.app"
verify_developer_id "$app"
version=$(plutil -extract CFBundleShortVersionString raw -o - "$app/Contents/Info.plist")
dmg="$PWD/dist/Hi-Skydive-$version-universal.dmg"
volume='Hi Skydive'
mount="/Volumes/$volume"
if [[ -e "$mount" || -e "$dmg" ]]; then
    print -u2 "Eject the previous $volume disk and move aside any previous installer first."
    exit 1
fi

# Finder stores an alias to the working image in .DS_Store. Keep it out of the home folder.
work=$(mktemp -d /private/tmp/hi-skydive.XXXXXXXX)
attached=0
function cleanup_image {
    if (( attached )); then hdiutil detach "$mount" || return; fi
    for file in "$work"/{working.dmg,background.tiff,background@2x.tiff}; do
        if [[ -f "$file" ]]; then rm "$file"; fi
    done
    rmdir "$work"
}
trap cleanup_image EXIT
hdiutil create -size 32m -fs HFS+ -volname "$volume" "$work/working.dmg"
hdiutil attach -readwrite -noverify -noautoopen -nobrowse "$work/working.dmg"
attached=1
[[ -d "$mount" ]]
./Scripts/installer-content.zsh "$mount" "$work"
[[ -s "$mount/.DS_Store" && "$(readlink "$mount/Applications")" == /Applications ]]
verify_developer_id "$mount/Hi Skydive.app"
hdiutil detach "$mount"
attached=0
if LC_ALL=C grep -aEq '(/Users/|/:Users:|/private/var/folders/)' "$work/working.dmg"; then
    print -u2 'Unexpected personal paths in disk image.'
    exit 1
fi
hdiutil convert "$work/working.dmg" -format UDZO -imagekey zlib-level=9 -o "$dmg"
codesign --sign "$SIGN_IDENTITY" --timestamp --identifier "$BUNDLE_ID.installer" "$dmg"
codesign --verify --strict --verbose=2 "$dmg"
hdiutil verify "$dmg"
print -r -- "$dmg"
