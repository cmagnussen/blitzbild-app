# Vorlage für ein eigenes Homebrew-Tap, z. B. github.com/cmagnussen/homebrew-tap
# Ablage dort unter Casks/contact-sheet.rb. Danach installieren Nutzer mit:
#   brew install --cask cmagnussen/tap/contact-sheet
#
# Vor dem Einsatz {{VERSION}} und {{SHA256}} ersetzen (SHA256 steht in
# SHA256SUMS.txt des Releases, Zeile Contact-Sheet-<version>.dmg).
# Hinweis: Homebrew 5 hat --no-quarantine entfernt. Ohne Developer-ID-Signatur
# und Notarisierung blockiert Gatekeeper die App auch bei Installation per brew.
cask "contact-sheet" do
  version "{{VERSION}}"
  sha256 "{{SHA256}}"

  url "https://github.com/cmagnussen/contact-sheet/releases/download/v#{version}/Contact-Sheet-#{version}.dmg"
  name "Contact Sheet"
  desc "Native contact sheet for culling photo folders by keyboard"
  homepage "https://github.com/cmagnussen/contact-sheet"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sonoma"

  app "Contact Sheet.app"

  zap trash: [
    "~/Library/Preferences/de.kontaktbogen.studio.plist",
    "~/Library/Caches/de.kontaktbogen.studio",
    "~/Library/Application Support/Kontaktbogen Studio",
  ]
end
