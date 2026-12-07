# Vorlage für ein eigenes Homebrew-Tap, z. B. github.com/cmagnussen/homebrew-tap
# Ablage dort unter Casks/blitzbild.rb. Danach installieren Nutzer mit:
#   brew install --cask cmagnussen/tap/blitzbild
#
# Vor dem Einsatz {{VERSION}} und {{SHA256}} ersetzen (SHA256 steht in
# SHA256SUMS.txt des Releases, Zeile Blitzbild-<version>.dmg).
# Hinweis: Homebrew 5 hat --no-quarantine entfernt. Ohne Developer-ID-Signatur
# und Notarisierung blockiert Gatekeeper die App auch bei Installation per brew.
cask "blitzbild" do
  version "{{VERSION}}"
  sha256 "{{SHA256}}"

  url "https://github.com/cmagnussen/blitzbild-app/releases/download/v#{version}/Blitzbild-#{version}.dmg"
  name "Blitzbild"
  desc "Fast keyboard contact sheet for picking the best photos from a folder"
  homepage "https://blitzbild.com"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sonoma"

  app "Blitzbild.app"

  # The bundle identifier and data folders keep their original names so
  # existing selections, ratings and API keys survive the rename.
  zap trash: [
    "~/Library/Preferences/de.kontaktbogen.studio.plist",
    "~/Library/Caches/de.kontaktbogen.studio",
    "~/Library/Caches/de.kontaktbogen.native",
    "~/Library/Application Support/Kontaktbogen Studio",
  ]
end
