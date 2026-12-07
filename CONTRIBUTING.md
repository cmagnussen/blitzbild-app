# Mitmachen

Danke, dass du dir Blitzbild anschaust.

Beiträge sollen Blitzbild besser benutzbar machen oder leichter zu verstehen, zu bauen, zu forken und sicher zu erweitern.

## Gute erste Beiträge

- Bauanleitung verbessern
- unklare Texte in der App korrigieren
- Fehlermeldungen verständlicher machen
- Erfahrungen mit lokalen Bildmodellen dokumentieren
- einen Tastaturbefehl ergänzen, der beim Sichten fehlt

## Vor einem Pull Request

Bitte schreib dazu:

- was sich ändert
- warum
- wie du es getestet hast
- ob du mit KI-Coding-Tools gearbeitet hast

Halte Änderungen klein. Kein Aufräumen nebenbei im selben PR.

## Lokal bauen

```sh
./build.sh
open "build/Blitzbild.app"
```

Du brauchst Apples Command Line Tools oder Xcode mit dem macOS-15-SDK oder neuer.

## Sicherheit und Datenschutz

- Nie API-Schlüssel, Zugangsdaten oder private Fotos committen.
- Keine Telemetrie, keine gehosteten Dienste und keine neuen Abhängigkeiten ohne vorheriges Issue.
- Änderungen, die beeinflussen, welche Daten den Mac verlassen, im PR ausdrücklich nennen.
- Ehrlich bleiben: „lokal“ nur, wenn es wirklich auf dem Gerät läuft.

## Grenzen des Projekts

Blitzbild ist eine native Mac-App zum Sichten und Auswählen. Nicht geplant sind Bildbearbeitung, eine Mediathek, Konten oder ein Server. Größere Richtungswechsel bitte erst in einem Issue besprechen.

Die Landingpage liegt in [`site/`](site/README.md). Dort gelten dieselben Regeln.
