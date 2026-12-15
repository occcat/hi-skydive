on run argv
    set volumeName to item 1 of argv
    tell application "Finder"
        tell disk volumeName
            open
            delay 0.5
            set viewWindow to container window
            set current view of viewWindow to icon view
            set toolbar visible of viewWindow to false
            set statusbar visible of viewWindow to false
            set bounds of viewWindow to {130, 110, 850, 600}
            set opts to icon view options of viewWindow
            set arrangement of opts to not arranged
            set icon size of opts to 112
            set text size of opts to 13
            set label position of opts to bottom
            set shows item info of opts to false
            set background picture of opts to file ".background:Installer.tiff"
            set position of item "Hi Skydive.app" to {190, 232}
            set position of item "Applications" to {530, 232}
            update without registering applications
            delay 1
            close viewWindow
            delay 1
        end tell
    end tell
end run
