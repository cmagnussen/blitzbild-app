#!/bin/bash
# Packs build/Blitzbild.app into a DMG and a ZIP for GitHub Releases.
# Without signing secrets the app stays ad hoc signed (as built by build.sh).
# With a Developer ID certificate in the keychain (DEVELOPER_ID_IDENTITY, or
# found automatically when exactly one is installed), the app is re-signed with
# hardened runtime. Notarization runs when credentials for notarytool exist:
#   App Store Connect API key: APPLE_API_KEY_P8 (base64 of the .p8),
#                              APPLE_API_KEY_ID, APPLE_API_ISSUER_ID
#   or Apple ID:               APPLE_ID, APPLE_TEAM_ID, APPLE_APP_PASSWORD
# DMG and ZIP are then notarized and stapled. See docs/release-signing.md.
set -euo pipefail
cd "$(dirname "$0")/.."

app="build/Blitzbild.app"
out="dist"
[[ -d "$app" ]] || { echo "Fehlt: $app (zuerst ./build.sh ausführen)" >&2; exit 1; }
rm -rf "$out"; mkdir -p "$out"

version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Info.plist)
identity="${DEVELOPER_ID_IDENTITY:-}"
if [[ -z "$identity" ]]; then
  found=$(security find-identity -v -p codesigning 2>/dev/null | grep -o '"Developer ID Application: [^"]*"' | sort -u || true)
  if [[ $(printf '%s\n' "$found" | grep -c . || true) == 1 ]]; then
    identity=$(printf '%s' "$found" | tr -d '"')
  fi
fi

notary_args=()
if [[ -n "${APPLE_API_KEY_P8:-}" && -n "${APPLE_API_KEY_ID:-}" && -n "${APPLE_API_ISSUER_ID:-}" ]]; then
  key_dir=$(mktemp -d)
  key_file="$key_dir/AuthKey.p8"
  printf '%s' "$APPLE_API_KEY_P8" | base64 --decode > "$key_file"
  notary_args=(--key "$key_file" --key-id "$APPLE_API_KEY_ID" --issuer "$APPLE_API_ISSUER_ID")
elif [[ -n "${APPLE_ID:-}" && -n "${APPLE_TEAM_ID:-}" && -n "${APPLE_APP_PASSWORD:-}" ]]; then
  notary_args=(--apple-id "$APPLE_ID" --team-id "$APPLE_TEAM_ID" --password "$APPLE_APP_PASSWORD")
fi
notarize=false
if [[ -n "$identity" && ${#notary_args[@]} -gt 0 ]]; then
  notarize=true
elif [[ ${#notary_args[@]} -gt 0 ]]; then
  echo "::warning::Notarisierungsdaten vorhanden, aber kein Developer-ID-Zertifikat. Es wird nicht notarisiert."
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
  local result id
  result=$(xcrun notarytool submit "$1" "${notary_args[@]}" --wait --output-format json)
  echo "$result"
  id=$(printf '%s' "$result" | /usr/bin/plutil -extract id raw -o - - 2>/dev/null || true)
  if ! printf '%s' "$result" | grep -q '"status" *: *"Accepted"'; then
    [[ -n "$id" ]] && xcrun notarytool log "$id" "${notary_args[@]}" || true
    echo "::error::Notarisierung von $1 fehlgeschlagen." >&2
    exit 1
  fi
}

# ZIP: notarize the app inside a temporary ZIP, staple the app, then zip again.
zip="$out/Blitzbild.zip"
ditto -c -k --sequesterRsrc --keepParent "$app" "$zip"
if $notarize; then
  notarize_file "$zip"
  xcrun stapler staple "$app"
  rm "$zip"
  ditto -c -k --sequesterRsrc --keepParent "$app" "$zip"
fi

# DMG with the app and a link to /Applications for drag-and-drop install.
stage=$(mktemp -d)
trap 'rm -rf "$stage" "${key_dir:-}"' EXIT
ditto "$app" "$stage/Blitzbild.app"
ln -s /Applications "$stage/Programme"
dmg="$out/Blitzbild.dmg"
hdiutil create -volname "Blitzbild $version" -srcfolder "$stage" -ov -format UDZO "$dmg"
if [[ -n "$identity" ]]; then
  codesign --force --timestamp --sign "$identity" "$dmg"
fi
if $notarize; then
  notarize_file "$dmg"
  xcrun stapler staple "$dmg"
  spctl --assess --type execute --verbose=2 "$app"
  spctl --assess --type open --context context:primary-signature --verbose=2 "$dmg"
fi

# Versioned copies for the archive, stable names for /releases/latest/download/.
cp "$dmg" "$out/Blitzbild-$version.dmg"
cp "$zip" "$out/Blitzbild-$version.zip"
(cd "$out" && shasum -a 256 *.dmg *.zip > SHA256SUMS.txt)
echo "Fertig: $out/ (Version $version, notarisiert: $notarize)"
ls -l "$out"
