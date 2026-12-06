#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
app="$stage/Contact Sheet.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$stage/Kamera.iconset" build
cp Info.plist "$app/Contents/Info.plist"
xcrun swift Icon.swift "$stage/icon.png"
for size in 16 32 128 256 512; do
  for scale in 1 2; do
    suffix=""
    if [[ $scale == 2 ]]; then suffix="@2x"; fi
    sips -z "$((size*scale))" "$((size*scale))" "$stage/icon.png" --out "$stage/Kamera.iconset/icon_${size}x${size}${suffix}.png" >/dev/null
  done
done
iconutil -c icns "$stage/Kamera.iconset" -o "$app/Contents/Resources/Kamera.icns"
for arch in arm64 x86_64; do
  xcrun swiftc -O -module-cache-path "$stage/modules" -target "$arch-apple-macos14.0" App.swift Analysis.swift BookReview.swift Commands.swift Library.swift Providers.swift Review.swift Welcome.swift -o "$stage/$arch"
done
lipo -create "$stage/arm64" "$stage/x86_64" -output "$app/Contents/MacOS/ContactSheet"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
ditto "$app" "build/Contact Sheet.app"
ditto -c -k --sequesterRsrc --keepParent "$app" "$stage/Contact Sheet.zip"
mv "$stage/Contact Sheet.zip" build/
echo "Fertig: build/Contact Sheet.app"
