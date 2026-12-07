#!/bin/bash
# Packs build/Contact Sheet.app into a DMG and a ZIP for GitHub Releases.
# Without signing secrets the app stays ad hoc signed (as built by build.sh).
# With DEVELOPER_ID_IDENTITY set, the app is re-signed with a Developer ID
# certificate and hardened runtime; with APPLE_ID, APPLE_TEAM_ID and
# APPLE_APP_PASSWORD also set, DMG and ZIP are notarized and stapled.
set -euo pipefail
cd "$(dirname "$0")/.."

app="build/Contact Sheet.app"
out="dist"
[[ -d "$app" ]] || { echo "Fehlt: $app (zuerst ./build.sh ausführen)" >&2; exit 1; }
rm -rf "$out"; mkdir -p "$out"

version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Info.plist)
identity="${DEVELOPER_ID_IDENTITY:-}"
notarize=false
if [[ -n "$identity" && -n "${APPLE_ID:-}" && -n "${APPLE_TEAM_ID:-}" && -n "${APPLE_APP_PASSWORD:-}" ]]; then
  notarize=true
fi

if [[ -n "$identity" ]]; then
  echo "Signiere mit Developer ID: $identity"
  codesign --force --options runtime --timestamp --sign "$identity" "$app"
  codesign --verify --strict --verbose=2 "$app"
else
  echo "Keine Developer ID gesetzt: App bleibt ad hoc signiert."
fi

notarize_file() {
  $notarize || return 0
  echo "Notarisiere $1"
  xcrun notarytool submit "$1" --apple-id "$APPLE_ID" --team-id "$APPLE_TEAM_ID" \
    --password "$APPLE_APP_PASSWORD" --wait
}

# ZIP: notarize the app inside a temporary ZIP, staple the app, then zip again.
zip="$out/Contact-Sheet.zip"
ditto -c -k --sequesterRsrc --keepParent "$app" "$zip"
if $notarize; then
  notarize_file "$zip"
  xcrun stapler staple "$app"
  rm "$zip"
  ditto -c -k --sequesterRsrc --keepParent "$app" "$zip"
fi

# DMG with the app and a link to /Applications for drag-and-drop install.
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
ditto "$app" "$stage/Contact Sheet.app"
ln -s /Applications "$stage/Programme"
dmg="$out/Contact-Sheet.dmg"
hdiutil create -volname "Contact Sheet $version" -srcfolder "$stage" -ov -format UDZO "$dmg"
if [[ -n "$identity" ]]; then
  codesign --force --timestamp --sign "$identity" "$dmg"
fi
if $notarize; then
  notarize_file "$dmg"
  xcrun stapler staple "$dmg"
fi

# Versioned copies for the archive, stable names for /releases/latest/download/.
cp "$dmg" "$out/Contact-Sheet-$version.dmg"
cp "$zip" "$out/Contact-Sheet-$version.zip"
(cd "$out" && shasum -a 256 *.dmg *.zip > SHA256SUMS.txt)
echo "Fertig: $out/ (Version $version, notarisiert: $notarize)"
ls -l "$out"
