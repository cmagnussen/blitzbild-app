# Contact Sheet

Ein nativer Kontaktbogen für macOS. Sichte einen Bildordner per Tastatur, lege ein Ziel für dein Fotobuch fest und vergleiche ähnliche Aufnahmen direkt. Der gelbe Rahmen zeigt den Bildcursor. Diagonalen und goldener Schnitt lassen sich bei Bedarf einblenden.

## Auf dem Mac starten

Die App läuft ab macOS 14 auf Apple Silicon und Intel. Für den privaten Test öffne das verschlüsselte Disk-Image mit dem separat mitgeteilten Passwort und ziehe **Contact Sheet** in **Programme**. Der Testbuild ist ad hoc signiert. Falls Gatekeeper die heruntergeladene App sperrt, kannst du alternativ aus dem privaten Repository selbst bauen.

## Aus dem Quellcode installieren

Lade dieses Repository als ZIP und entpacke es oder klone es mit Git. Zum Bauen brauchst du Apples Command Line Tools oder Xcode mit dem macOS-15-SDK oder neuer. Öffne das Terminal im entpackten Projektordner.

```sh
xcode-select --install  # einmalig, falls die Entwicklerwerkzeuge fehlen
./build.sh
open "build/Contact Sheet.app"
```

Der Build erzeugt die App für beide Architekturen und ihr eigenes Kamera-Icon. Ziehe die fertige App für die dauerhafte Installation in Programme. Für die manuelle Bildsichtung genügt die App.

## Die erste Sichtung

1. Öffne einen Bildordner mit **⌘O**. Navigiere mit den Pfeiltasten, öffne die Großansicht mit der Leertaste.
2. **P** übernimmt das Bild und geht weiter. **X** schaltet die Auswahl am aktuellen Bild um. **S** wechselt zwischen allen Bildern und deiner Auswahl.
3. **J** öffnet die Bücher des aktuellen Ordners. Gib deinem Buch einen Titel und ein Ziel.
4. **M** markiert Vergleichsvarianten. **C** öffnet den Vergleich. Übernimm den Favoriten bei Bedarf ins Buch.
5. Mit **E** kopierst du die ausgewählten Originale in einen neuen Ordner. **⌘K** zeigt alle Befehle.

## KI und Datenschutz

Apple Vision läuft auf dem Mac. Für ein lokales Sprach-Bild-Modell starte in LM Studio ein Vision-Modell und den lokalen Server auf Port 1234. Wähle das geladene Modell in den Einstellungen. Modellgewichte und LM Studio sind separat erhältlich.

Für OpenAI oder Anthropic gibst du deinen eigenen API-Schlüssel unter **Einstellungen** ein. Contact Sheet speichert ihn im lokalen macOS-Schlüsselbund. Jeder Mac wird separat eingerichtet. Bei einem Cloud-Auftrag erhält der gewählte Anbieter verkleinerte Bildvorschauen. Beim Buchvergleich erhält er zusätzlich das Buchziel. Es gelten seine Nutzungskosten. Der Buchvergleich unterstützt LM Studio und OpenAI. Die Einzelbewertung unterstützt zusätzlich Anthropic.

Buchziele, Auswahl und Bewertungs-Cache bleiben auf dem jeweiligen Mac. Vercel dient dem Bezug des privaten Installationsmediums. Die native App benötigt diesen Dienst im Betrieb nicht.

## Lizenz

Der Quellcode und das erzeugte Kamera-Icon stehen unter der MIT-Lizenz. Beispiel- und Hochzeitsfotos sowie Schlüssel gehören nicht zur Distribution. Die Gestaltung greift die fotografische Kontaktbogen-Tradition auf. Contact Sheet ist ein eigenständiges Projekt.
