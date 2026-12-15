#!/bin/zsh
set -eu
cd "${0:A:h:h}"
source Scripts/config.zsh
app="$PWD/Hi Skydive.app"
if [[ -n ${TEAM_ID:-} ]]; then
    verify_developer_id "$app"
else
    /usr/bin/codesign --verify --strict --verbose=2 "$app"
fi
/usr/bin/codesign --display --verbose=4 "$app" 2>&1 | grep -E '^(Identifier|Authority|TeamIdentifier|Timestamp|CodeDirectory|Signature)='
[[ $(plutil -extract CFBundleIdentifier raw -o - "$app/Contents/Info.plist") == "$BUNDLE_ID" ]]
[[ $(plutil -extract LSUIElement raw -o - "$app/Contents/Info.plist") == false ]]
[[ -s "$app/Contents/Resources/AppIcon.icns" ]]
if [[ ${1:-} == --app-only ]]; then exit 0; fi
job="$HOME/Library/LaunchAgents/$BUNDLE_ID.plist"
expected=$(./Scripts/launch-agent.zsh)
/usr/bin/plutil -lint "$job"
/usr/bin/cmp <(plutil -convert xml1 -o - "$expected") <(plutil -convert xml1 -o - "$job")
exe=$(plutil -extract ProgramArguments.0 raw -o - "$job")
listing=$(/bin/launchctl print "gui/$(id -u)/$BUNDLE_ID")
print -r -- "$listing" | grep -F "program = $exe"
print -r -- "$listing" | grep -E '(state = running|pid = |properties = )'
[[ "$listing" == *"state = running"* ]]
print 'Verified the app, login configuration and running job.'
