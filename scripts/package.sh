#!/bin/bash
# Packs px0 Desktop for a release, in build/dist:
#   px0-Desktop-<version>.dmg   the app and a link to Applications, to drag across
#   px0-Desktop-<version>.zip   a folder with
#       px0 Desktop.app   for Apple silicon and Intel Macs
#       install.sh        copies it to /Applications and clears the "downloaded" flag
#       INSTALL.txt       what it is, how to install it, how to remove it
# The version comes from the VERSION file.
#
# The app is signed ad hoc, as build.sh signs it. It is NOT notarised by Apple, so macOS won't open a downloaded
# copy until the person chooses "Open Anyway" in System Settings, or install.sh has cleared the flag; the README
# and INSTALL.txt say so. Notarising needs an Apple Developer ID certificate.
set -euo pipefail
cd "$(dirname "$0")/.."

./build.sh

VERSION="$(plutil -extract CFBundleShortVersionString raw "build/px0 Desktop.app/Contents/Info.plist")"
NAME="px0-Desktop-$VERSION"
DIST="build/dist"
STAGE="$DIST/px0 Desktop"
rm -rf "$DIST"
mkdir -p "$STAGE"

ditto "build/px0 Desktop.app" "$STAGE/px0 Desktop.app"
DAY="$(date +%Y-%m-%d)"
sed -e "s/@VERSION@/$VERSION/g" -e "s/@DATE@/$DAY/g" scripts/package/INSTALL.txt > "$STAGE/INSTALL.txt"
cp scripts/package/install.sh "$STAGE/install.sh"
chmod +x "$STAGE/install.sh"

# Nothing of this Mac travels along, and the signature must still hold.
find "$STAGE" -name .DS_Store -delete
xattr -cr "$STAGE"
codesign --verify --deep --strict "$STAGE/px0 Desktop.app"

ZIP="$DIST/$NAME.zip"
ditto -c -k --norsrc --keepParent "$STAGE" "$ZIP"

# The disk image: the same app beside a link to Applications.
IMAGE_STAGE="$DIST/image"
mkdir -p "$IMAGE_STAGE"
ditto "$STAGE/px0 Desktop.app" "$IMAGE_STAGE/px0 Desktop.app"
ln -s /Applications "$IMAGE_STAGE/Applications"
DMG="$DIST/$NAME.dmg"
hdiutil create -quiet -volname "px0 Desktop $VERSION" -srcfolder "$IMAGE_STAGE" -ov -format UDZO "$DMG"
rm -rf "$IMAGE_STAGE"

for FILE in "$DMG" "$ZIP"; do
  echo "Packed $PWD/$FILE ($(du -h "$FILE" | cut -f1 | tr -d ' '))  sha256 $(shasum -a 256 "$FILE" | cut -d' ' -f1)"
done
