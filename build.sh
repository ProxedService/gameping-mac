#!/bin/bash
# Сборка GamePing.app (Apple Silicon + Intel). С флагом --install ставит в /Applications.
# Builds GamePing.app (Apple Silicon + Intel). With --install copies it to /Applications.
set -euo pipefail
cd "$(dirname "$0")"
VERSION=1.0.1
APP=build/GamePing.app
rm -rf build && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
for arch in arm64 x86_64; do
  xcrun swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" main.swift -o "build/GamePing-$arch" -framework Cocoa
done
lipo -create build/GamePing-arm64 build/GamePing-x86_64 -output "$APP/Contents/MacOS/GamePing"
rm build/GamePing-arm64 build/GamePing-x86_64
cp icon/GamePing.icns icon/tank-menubar.png "$APP/Contents/Resources/"
cp install-permission.sh "$APP/Contents/Resources/" && chmod 755 "$APP/Contents/Resources/install-permission.sh"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>com.proxedservice.gameping</string>
  <key>CFBundleName</key><string>GamePing</string>
  <key>CFBundleDisplayName</key><string>GamePing</string>
  <key>CFBundleIconFile</key><string>GamePing</string>
  <key>CFBundleExecutable</key><string>GamePing</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --deep -s - "$APP"
(cd build && ditto -c -k --keepParent GamePing.app GamePing-macOS-universal.zip)
echo "Готово / Built: $APP, build/GamePing-macOS-universal.zip"
if [ "${1:-}" = "--install" ]; then
  pkill -x GamePing 2>/dev/null || true
  rm -rf /Applications/GamePing.app && cp -R "$APP" /Applications/
  echo "Установлено / Installed: /Applications/GamePing.app"
fi
