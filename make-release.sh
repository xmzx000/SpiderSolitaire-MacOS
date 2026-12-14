#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h}"
APP_DIR="$PROJECT_DIR/蜘蛛纸牌.app"
INFO_PLIST="$PROJECT_DIR/AppBundle/Info.plist"
RELEASE_DIR="$PROJECT_DIR/Release"

SHORT_VERSION="$(plutil -extract CFBundleShortVersionString raw "$INFO_PLIST")"
BUILD_VERSION="$(plutil -extract CFBundleVersion raw "$INFO_PLIST")"
MINIMUM_SYSTEM="$(plutil -extract LSMinimumSystemVersion raw "$INFO_PLIST")"
RELEASE_BASE="SpiderSolitaire-$SHORT_VERSION-build-$BUILD_VERSION-macOS$MINIMUM_SYSTEM-Universal2"

"$PROJECT_DIR/build-app.sh"

STAGING_DIR="$(mktemp -d /private/tmp/spider-release-stage.XXXXXX)"
RW_IMAGE="$STAGING_DIR/$RELEASE_BASE-rw.dmg"
FINAL_DMG="$RELEASE_DIR/$RELEASE_BASE.dmg"
FINAL_ZIP="$RELEASE_DIR/$RELEASE_BASE.zip"
MOUNTED_DEVICE=""

cleanup_mount() {
  if [[ -n "$MOUNTED_DEVICE" ]]; then
    hdiutil detach "$MOUNTED_DEVICE" -quiet || true
  fi
}
trap cleanup_mount EXIT

mkdir -p "$RELEASE_DIR" "$STAGING_DIR/source/.background"
ditto "$APP_DIR" "$STAGING_DIR/source/蜘蛛纸牌.app"
ln -s /Applications "$STAGING_DIR/source/应用程序"
xcrun swift "$PROJECT_DIR/Design/render-dmg-background.swift" "$STAGING_DIR/source/.background/background.png"

hdiutil create \
  -volname "蜘蛛纸牌" \
  -srcfolder "$STAGING_DIR/source" \
  -format UDRW \
  -ov \
  "$RW_IMAGE" >/dev/null

ATTACH_OUTPUT="$(hdiutil attach "$RW_IMAGE" -readwrite -noverify -noautoopen)"
MOUNTED_DEVICE="$(print -r -- "$ATTACH_OUTPUT" | awk '/^\/dev\// { print $1; exit }')"
MOUNT_DIR="$(print -r -- "$ATTACH_OUTPUT" | awk -F '\t' '$NF ~ /^\/Volumes\// { print $NF; exit }')"

xcrun SetFile -a V "$MOUNT_DIR/.background"
sleep 1

osascript <<APPLESCRIPT
tell application "Finder"
    tell disk "蜘蛛纸牌"
        open
        set theWindow to container window
        set current view of theWindow to icon view
        set toolbar visible of theWindow to false
        set statusbar visible of theWindow to false
        set pathbar visible of theWindow to false
        set bounds of theWindow to {100, 100, 760, 520}
        set theOptions to icon view options of theWindow
        set arrangement of theOptions to not arranged
        set icon size of theOptions to 112
        set text size of theOptions to 13
        set background picture of theOptions to file ".background:background.png"
        set position of item "蜘蛛纸牌.app" of theWindow to {170, 225}
        set position of item "应用程序" of theWindow to {490, 225}
        update without registering applications
        delay 2
        close theWindow
    end tell
end tell
APPLESCRIPT

sync
hdiutil detach "$MOUNTED_DEVICE" -quiet
MOUNTED_DEVICE=""

hdiutil convert "$RW_IMAGE" \
  -format UDZO \
  -imagekey zlib-level=9 \
  -ov \
  -o "$FINAL_DMG" >/dev/null

ditto -c -k --sequesterRsrc --keepParent "$APP_DIR" "$FINAL_ZIP"
shasum -a 256 "$FINAL_ZIP" "$FINAL_DMG" > "$RELEASE_DIR/SHA256SUMS.txt"

hdiutil verify "$FINAL_DMG" >/dev/null
unzip -t "$FINAL_ZIP" >/dev/null

echo "已生成：$FINAL_DMG"
echo "已生成：$FINAL_ZIP"
echo "已生成：$RELEASE_DIR/SHA256SUMS.txt"
