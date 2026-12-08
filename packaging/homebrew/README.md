# Homebrew-Tap für Blitzbild

Ein eigenes Tap ist ein öffentliches GitHub-Repository mit dem Namen
`homebrew-tap`. Nutzer installieren dann mit
`brew install --cask cmagnussen/tap/blitzbild`.

**Erst nach der ersten notarisierten Version starten** (siehe
`docs/release-signing.md`). Homebrew kennt `--no-quarantine` nicht mehr, eine
ad hoc signierte App würde Gatekeeper also auch nach `brew install` blockieren.

## Einmalig anlegen

1. Neues öffentliches Repository `cmagnussen/homebrew-tap` anlegen
   (Name muss mit `homebrew-` beginnen), mit README.
2. Cask erzeugen und einchecken:
   ```sh
   git clone https://github.com/cmagnussen/homebrew-tap ../homebrew-tap
   mkdir -p ../homebrew-tap/Casks
   ./packaging/homebrew/render-cask.sh 3.0.1 > ../homebrew-tap/Casks/blitzbild.rb
   cd ../homebrew-tap && git add Casks && git commit -m "blitzbild 3.0.1" && git push
   ```
3. Testen:
   ```sh
   brew tap cmagnussen/tap
   brew audit --cask --strict --online cmagnussen/tap/blitzbild
   brew install --cask cmagnussen/tap/blitzbild
   ```
4. Auf blitzbild.com und im README die Zeile `brew install --cask cmagnussen/tap/blitzbild` ergänzen.

## Bei jedem Release

Nach dem Veröffentlichen `render-cask.sh <version>` erneut ausführen und im Tap
committen. Das ließe sich später per Action automatisieren; dafür bräuchte
dieses Repository einen Token mit Schreibrecht auf das Tap.
