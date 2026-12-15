#!/bin/zsh
# Generate an inspectable user-specific plist. Loading it is a separate step.
set -eu
cd "${0:A:h:h}"
source Scripts/config.zsh
app="$PWD/Hi Skydive.app"
exe="$app/Contents/MacOS/hi-skydive"
if [[ ! -x "$exe" || $(plutil -extract CFBundleIdentifier raw -o - "$app/Contents/Info.plist") != "$BUNDLE_ID" ]]; then
    print -u2 'Build Hi Skydive.app first and check that its bundle ID matches the configuration.'
    exit 1
fi
mkdir -p .build
job=".build/$BUNDLE_ID.plist"
cp Config/LaunchAgent.plist "$job"
plutil -replace Label -string "$BUNDLE_ID" "$job"
plutil -insert AssociatedBundleIdentifiers.0 -string "$BUNDLE_ID" "$job"
plutil -insert ProgramArguments.0 -string "$exe" "$job"
plutil -replace StandardOutPath -string "$HOME/Library/Logs/HiSkydive.log" "$job"
plutil -replace StandardErrorPath -string "$HOME/Library/Logs/HiSkydive.error.log" "$job"
plutil -lint -s "$job"
print -r -- "$PWD/$job"
