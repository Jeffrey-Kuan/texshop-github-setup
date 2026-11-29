#!/bin/bash
# build.sh -- makes "TeXShop GitHub Setup.app" and a disk image to send out.
#
#   ./build.sh                 build the app, unsigned, in build/
#   ./build.sh --sign          also sign it, have Apple check it (notarize),
#                              and make build/TeXShop-GitHub-Setup.dmg
#
# For --sign, set these first (see README.md, "Signing"):
#   SIGN_IDENTITY     for example "Developer ID Application: Your Name (TEAMID)"
#   NOTARY_PROFILE    the name given to  xcrun notarytool store-credentials
#
# vendor/gh must be GitHub's command line tool for macOS (the universal
# build, so that it runs on both Apple silicon and Intel Macs), and
# vendor/LICENSE its licence. See README.md, "GitHub's command line tool".

set -e
cd "$(dirname "$0")"
. ./config.sh

out=build
app="$out/$APP_NAME.app"
rm -rf "$out"; mkdir -p "$out"

osacompile -o "$app" Setup.applescript
res="$app/Contents/Resources"
cp setup.sh config.sh "$res/"
mkdir -p "$res/payload"
cp payload/GitHub-PDF.engine payload/github-pdf-cancel payload/github-pdf-copilot payload/github-pdf-changes payload/github-pdf-report payload/github-pdf-open payload/github-pdf-news payload/github-pdf-minutes payload/github-pdf-known \
   payload/GitHub-PDF-quotes.txt payload/macro-cancel.xml payload/macro-copilot.xml payload/macro-changes.xml payload/macro-open-good.xml payload/macro-open-pdf.xml "$res/payload/"
chmod 755 "$res/setup.sh" "$res/payload/GitHub-PDF.engine" "$res/payload"/github-pdf-*
if [ -x vendor/gh ]; then
  mkdir -p "$res/payload/github-cli"
  cp vendor/gh "$res/payload/github-cli/gh"
  [ -f vendor/LICENSE ] && cp vendor/LICENSE "$res/payload/github-cli/LICENSE"
  echo "GitHub's command line tool: $(lipo -archs vendor/gh 2>/dev/null)"
else
  echo "NOTE: no vendor/gh. The app will only work on a Mac that already has gh."
fi

plist="$app/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string $BUNDLE_ID" "$plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $BUNDLE_ID" "$plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string $APP_VERSION" "$plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $APP_VERSION" "$plist"
xattr -cr "$app"
echo "Built: $app"

# Files were added after osacompile sealed the app: seal it again, without an
# identity. Enough for this Mac; replaced below when signing for real.
codesign --force -s - "$app" 2>/dev/null

[ "$1" = "--sign" ] || { echo "Unsigned. It runs on this Mac; other Macs will refuse it until it is signed (./build.sh --sign)."; exit 0; }

: "${SIGN_IDENTITY:?Set SIGN_IDENTITY (see README.md)}"
: "${NOTARY_PROFILE:?Set NOTARY_PROFILE (see README.md)}"

# Inside out: the bundled program first, then the app around it.
if [ -f "$res/payload/github-cli/gh" ]; then
  codesign --force --timestamp --options runtime -s "$SIGN_IDENTITY" "$res/payload/github-cli/gh"
fi
codesign --force --timestamp --options runtime -s "$SIGN_IDENTITY" "$app"
codesign --verify --strict --verbose=2 "$app"

dmg="$out/TeXShop-GitHub-Setup.dmg"
hdiutil create -quiet -volname "$APP_NAME" -srcfolder "$app" -ov -format UDZO "$dmg"
codesign --force --timestamp -s "$SIGN_IDENTITY" "$dmg"
xcrun notarytool submit "$dmg" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$dmg"
spctl -a -t open --context context:primary-signature -v "$dmg"
echo "Ready to send out: $dmg"
