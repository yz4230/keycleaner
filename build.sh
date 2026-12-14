#!/bin/zsh
set -e
cd "$(dirname "$0")"
APP=KeyCleaner.app
rm -rf $APP
mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
# アイコン生成
swift icon.swift icon.png
rm -rf AppIcon.iconset && mkdir AppIcon.iconset
for sz in 16 32 128 256 512; do
  sips -z $sz $sz icon.png --out AppIcon.iconset/icon_${sz}x${sz}.png >/dev/null
  sips -z $((sz*2)) $((sz*2)) icon.png --out AppIcon.iconset/icon_${sz}x${sz}@2x.png >/dev/null
done
iconutil -c icns AppIcon.iconset -o $APP/Contents/Resources/AppIcon.icns
rm -rf AppIcon.iconset
swiftc -O main.swift -o $APP/Contents/MacOS/KeyCleaner -framework Cocoa -framework IOKit
cat > $APP/Contents/Info.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>KeyCleaner</string>
  <key>CFBundleIdentifier</key><string>local.keycleaner</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>LSUIElement</key><true/>
  <key>CFBundleName</key><string>KeyCleaner</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
</dict>
</plist>
EOF
codesign --force --sign - $APP
echo "Built $APP"
