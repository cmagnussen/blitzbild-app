# Blitzbild

Der schnelle Kontaktbogen für macOS. Fotografen haben ihre Filme früher auf einem Kontaktbogen gesichtet: alle Bilder klein auf einem Blatt, die besten mit dem Stift eingekreist. Blitzbild macht das mit einem Bildordner auf dem Mac, per Tastatur und ohne Warten.

Sichte einen Bildordner per Tastatur, lege ein Ziel für dein Fotobuch fest und vergleiche ähnliche Aufnahmen direkt. Der gelbe Rahmen zeigt den Bildcursor. Diagonalen und goldener Schnitt lassen sich bei Bedarf einblenden.

## Installieren

Direkt von <https://blitzbild.com> oder hier aus GitHub.

Die App läuft ab macOS 14 auf Apple Silicon und Intel.

1. Lade die neueste **Blitzbild.dmg** unter [Releases](https://github.com/cmagnussen/blitzbild-app/releases/latest) herunter.
   Direktlink: <https://github.com/cmagnussen/blitzbild-app/releases/latest/download/Blitzbild.dmg>
2. Öffne die DMG und ziehe **Blitzbild** auf **Programme**.
3. Starte die App aus dem Programme-Ordner.

### Wenn macOS den Start blockiert

Solange ein Build nicht mit einer Apple Developer ID signiert und notarisiert ist, meldet Gatekeeper beim ersten Start, dass die App nicht überprüft werden kann. So öffnest du sie trotzdem:

1. Starte die App einmal und schließe die Meldung.
2. Öffne **Systemeinstellungen > Datenschutz & Sicherheit**.
3. Klicke unten bei Blitzbild auf **Dennoch öffnen** und bestätige.

Alternativ im Terminal: `xattr -dr com.apple.quarantine "/Applications/Blitzbild.app"`

Die Prüfsummen aller Dateien stehen im Release in `SHA256SUMS.txt`.

### Per Homebrew

Sobald das Homebrew-Tap eingerichtet ist:

```sh
brew install --cask cmagnussen/tap/blitzbild
```

## Aus dem Quellcode installieren

Lade dieses Repository als ZIP und entpacke es oder klone es mit Git. Zum Bauen brauchst du Apples Command Line Tools oder Xcode mit dem macOS-15-SDK oder neuer. Öffne das Terminal im entpackten Projektordner.

```sh
xcode-select --install  # einmalig, falls die Entwicklerwerkzeuge fehlen
./build.sh
open "build/Blitzbild.app"
```

Der Build erzeugt die App für beide Architekturen und ihr eigenes Icon. Ziehe die fertige App für die dauerhafte Installation in Programme. Mit `./packaging/package.sh` entstehen zusätzlich DMG und ZIP in `dist/`.

## Die erste Sichtung

1. Öffne einen Bildordner mit **⌘O**. Navigiere mit den Pfeiltasten, öffne die Großansicht mit der Leertaste.
2. **P** übernimmt das Bild und geht weiter. **X** schaltet die Auswahl am aktuellen Bild um. **S** wechselt zwischen allen Bildern und deiner Auswahl.
3. **J** öffnet die Bücher des aktuellen Ordners. Gib deinem Buch einen Titel und ein Ziel.
4. **M** markiert Vergleichsvarianten. **C** öffnet den Vergleich. Übernimm den Favoriten bei Bedarf ins Buch.
5. Mit **E** kopierst du die ausgewählten Originale in einen neuen Ordner. **⌘K** zeigt alle Befehle.

## KI und Datenschutz

Apple Vision läuft auf dem Mac. Für ein lokales Sprach-Bild-Modell starte in LM Studio ein Vision-Modell und den lokalen Server auf Port 1234. Wähle das geladene Modell in den Einstellungen. Modellgewichte und LM Studio sind separat erhältlich.

Für OpenAI oder Anthropic gibst du deinen eigenen API-Schlüssel unter **Einstellungen** ein. Blitzbild speichert ihn im lokalen macOS-Schlüsselbund. Jeder Mac wird separat eingerichtet. Bei einem Cloud-Auftrag erhält der gewählte Anbieter verkleinerte Bildvorschauen. Beim Buchvergleich erhält er zusätzlich das Buchziel. Es gelten seine Nutzungskosten. Der Buchvergleich unterstützt LM Studio und OpenAI. Die Einzelbewertung unterstützt zusätzlich Anthropic.

Buchziele, Auswahl und Bewertungs-Cache bleiben auf dem jeweiligen Mac.

Bundle-ID (`de.kontaktbogen.studio`), Schlüsselbund-Eintrag und Datenordner (`Kontaktbogen Studio`) tragen noch den ursprünglichen Namen. So bleiben Auswahl, Bewertungen und API-Schlüssel nach der Umbenennung erhalten.

## Neue Version veröffentlichen

Version in `Info.plist` erhöhen (`CFBundleShortVersionString` und `CFBundleVersion`), committen und einen passenden Tag pushen, z. B. `git tag v3.0.0 && git push origin v3.0.0`. Der Workflow **Release** baut die App und legt einen Release-Entwurf mit DMG, ZIP und Prüfsummen an. Veröffentlicht wird erst, wenn du den Entwurf unter Releases freigibst. Details zu Signierung und Notarisierung stehen in `.github/workflows/release.yml`.

## Mitmachen und Sicherheit

Fehler und Ideen gern als [Issue](https://github.com/cmagnussen/blitzbild-app/issues). Wie Pull Requests aussehen sollen, steht in [CONTRIBUTING.md](CONTRIBUTING.md). Sicherheitslücken bitte nach [SECURITY.md](SECURITY.md) melden, nicht öffentlich. Was du an Hilfe erwarten kannst, steht in [SUPPORT.md](SUPPORT.md).

## Entstehung

Blitzbild gehört zu den Apps, die Blackboat öffentlich baut, so wie [Blitztext](https://github.com/cmagnussen/blitztext-app). Christoph Magnussen hat es für ein Video auf seinem [YouTube-Kanal](https://www.youtube.com/@christophmagnussen) gebaut, mit Claude Code und Codex. Es soll vor allem anstoßen, eigene Werkzeuge zu bauen.

## Lizenz

Der Quellcode steht unter der [MIT-Lizenz](LICENSE). Frei und Open Source, gepflegt von Blackboat neben der Arbeit für Kunden, ohne Gewähr und ohne zugesagten Support.

Name, Logo, App-Icon sowie alle Fotos und Screenshots sind nicht Teil der Lizenz. Forks brauchen einen eigenen Namen, ein eigenes Icon und eigene Bilder, siehe [TRADEMARKS.md](TRADEMARKS.md). Hinweise zu Drittanbietern stehen in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Website: <https://blitzbild.com>, der Code der Seite liegt im Ordner [`site/`](site/README.md).
