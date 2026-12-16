#!/bin/sh
# Gera PrintMac.app na raiz do projeto.
set -e
swift build -c release
BIN=$(swift build -c release --show-bin-path)
APP=PrintMac.app
rm -rf $APP && mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
cp "$BIN/PrintMac" $APP/Contents/MacOS/
cp -R "$BIN"/PrintMac_PrintMac.bundle $APP/Contents/Resources/
ICONS=$(mktemp -d)/AppIcon.iconset && mkdir -p $ICONS
cp Sources/PrintMac/Assets.xcassets/AppIcon.appiconset/*.png $ICONS/
iconutil -c icns $ICONS -o $APP/Contents/Resources/AppIcon.icns
cat > $APP/Contents/Info.plist <<PL
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Print GNIX</string>
<key>CFBundleExecutable</key><string>PrintMac</string>
<key>CFBundleIdentifier</key><string>dev.gnix.print</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
</dict></plist>
PL
echo "OK: open $APP"
