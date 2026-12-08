#!/bin/bash
# Fills blitzbild.rb with the version and DMG checksum of a published release.
#   ./packaging/homebrew/render-cask.sh 3.0.1 > ../homebrew-tap/Casks/blitzbild.rb
set -euo pipefail
version="${1:?Version, z. B. 3.0.1}"
dir="$(cd "$(dirname "$0")" && pwd)"
sums=$(curl -fsSL "https://github.com/cmagnussen/blitzbild-app/releases/download/v$version/SHA256SUMS.txt")
sha=$(printf '%s\n' "$sums" | awk -v f="Blitzbild-$version.dmg" '$2 == f {print $1}')
[[ -n "$sha" ]] || { echo "Keine Prüfsumme für Blitzbild-$version.dmg gefunden" >&2; exit 1; }
sed -e "s/{{VERSION}}/$version/" -e "s/{{SHA256}}/$sha/" "$dir/blitzbild.rb" \
  | grep -v '^# Vor dem Einsatz\|^# SHA256SUMS.txt'
