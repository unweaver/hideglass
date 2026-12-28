#!/bin/zsh
# Builds HideGlass.app next to this script, with swiftc only (no Xcode project).
# Usage: ./build.sh [--install]
#   --install  also copies the app to ~/Applications and opens it
set -euo pipefail
cd "$(dirname "$0")"

NAME=HideGlass
BUNDLE_ID=io.github.keeper24.hidglass
VERSION=1.0.0
APP="build/$NAME.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -parse-as-library -swift-version 5 \
  -target "$(uname -m)-apple-macos26.0" \
  HideGlass.swift -o "$APP/Contents/MacOS/$NAME"

# App icon: Icon/HideGlass.icon (Icon Composer format) compiled by Xcode's actool into
# Assets.car plus a fallback .icns. Its picture is drawn by Icon/render.swift.
ICON_KEYS=""
if [[ -d Icon/HideGlass.icon ]]; then
  if xcrun actool Icon/HideGlass.icon --compile "$APP/Contents/Resources" \
       --platform macosx --minimum-deployment-target 26.0 --app-icon HideGlass \
       --output-partial-info-plist build/icon-info.plist >/dev/null 2>build/actool.log; then
    ICON_KEYS="<key>CFBundleIconName</key><string>HideGlass</string><key>CFBundleIconFile</key><string>HideGlass</string>"
  else
    echo "warning: app icon not compiled (see build/actool.log)" >&2
  fi
fi

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundleExecutable</key><string>$NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>26.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
  $ICON_KEYS
</dict>
</plist>
PLIST

codesign --force --sign - "$APP" >/dev/null
echo "Built $APP"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x "$NAME" 2>/dev/null || true
  sleep 0.5
  mkdir -p ~/Applications
  rm -rf ~/Applications/"$NAME.app"
  cp -R "$APP" ~/Applications/
  open ~/Applications/"$NAME.app"
  echo "Installed to ~/Applications/$NAME.app"
fi
