#!/bin/sh
# Gera "Print GNIX.dmg" (app Release + atalho para Applications). Sem notarização.
set -e
cd "$(dirname "$0")"
xcodebuild -project PrintMac.xcodeproj -scheme PrintMac -configuration Release \
  -derivedDataPath build clean build | tail -1
STAGE=$(mktemp -d)
cp -R "build/Build/Products/Release/Print GNIX.app" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "Print GNIX" -srcfolder "$STAGE" -ov -format UDZO "Print GNIX.dmg"
rm -rf "$STAGE"
echo "OK: Print GNIX.dmg"
