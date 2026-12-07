# Sicherheit

Blitzbild ist kostenlos und Open Source. Es steht ohne Gewähr und ohne zugesagten Support unter der MIT-Lizenz.

## Unterstützte Versionen

Sicherheitskorrekturen gibt es nur für den aktuellen Stand von `main` und das jeweils neueste Release.

## Eine Lücke melden

Bitte keine Sicherheitsdetails in einem öffentlichen Issue.

Nutze die private Meldung von Sicherheitslücken in diesem Repository (Security › Report a vulnerability). Ist sie noch nicht verfügbar, eröffne ein kurzes Issue mit dem Titel `Security contact request`, ohne technische Details.

Bitte keine API-Schlüssel, Zugangsdaten oder privaten Fotos in eine Meldung.

Hilfreich sind:

- was du gefunden hast
- wie es sich nachstellen lässt
- welche Daten oder Zugriffe betroffen sein könnten
- dein Vorschlag für eine Lösung, falls du einen hast

## Wie Blitzbild mit Daten umgeht

- Blitzbild liest die Bilder aus dem Ordner, den du öffnest, und verändert keine Originale. In deine Ordner schreibt es nur, wenn du die Auswahl mit **E** in einen neuen Ordner kopierst.
- Apple Vision läuft auf dem Mac. Ein lokales Sprach-Bild-Modell über LM Studio läuft ebenfalls auf dem Mac (`127.0.0.1:1234`).
- Wählst du OpenAI oder Anthropic, schickt Blitzbild verkleinerte Bildvorschauen und beim Buchvergleich das Buchziel direkt an diesen Anbieter. Es gibt keinen Server von uns dazwischen.
- API-Schlüssel liegen im macOS-Schlüsselbund. Auswahl, Buchziele und Bewertungs-Cache liegen in `~/Library/Application Support/Kontaktbogen Studio` und `~/Library/Caches`.
- Kein Konto, keine Telemetrie, kein Tracking in der App.
- Die App läuft ohne App Sandbox und ist ad hoc signiert, solange es keine Developer-ID-Signatur gibt. Prüfe die Prüfsummen in `SHA256SUMS.txt` im Release oder baue selbst aus dem Quellcode.

Nutze Blitzbild für vertrauliche Bilder nur nach eigener Prüfung, vor allem mit einem Cloud-Anbieter.
