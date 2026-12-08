# Blitzbild: Landingpage

Landingpage für [Blitzbild](https://blitzbild.com), den schnellen Kontaktbogen für den Mac (früher „Contact Sheet“). Gleiche Serie wie blitztext.de: helle Seite, Public Sans, Tastenkappen, ein echter Hotkey-Film aus der App.

## Lokal starten

```sh
npm install
npm run dev      # http://localhost:3000
npm run build    # Produktions-Build
```

Statische Vorschau ohne Server (zum Beispiel zum Teilen als Datei): `STATIC_EXPORT=1 npm run build`, das Ergebnis liegt in `out/`.

## Auf Vercel

Die Seite liegt im Ordner `site/` des App-Repositorys. In Vercel (Team „Blackboat dev“) ein neues Projekt aus diesem Repository anlegen und dabei **Root Directory** auf `site` stellen, Framework „Next.js“, keine Umgebungsvariablen nötig. Dann unter Settings › Domains `blitzbild.com` (und `www.blitzbild.com` als Weiterleitung) hinzufügen. Hängt die Domain noch an einem anderen Projekt, bietet Vercel an, sie zu verschieben.

Die Seite geht von `https://blitzbild.com` als Adresse aus (Canonical, Social-Vorschau). Für eine andere Adresse `NEXT_PUBLIC_SITE_URL` setzen.

## Live schalten

Alles, was sich mit der Veröffentlichung ändert, steht in `lib/site.ts`:

- `released: false` zeigt Download- und GitHub-Buttons als „bald“, `/download` führt zurück auf die Seite.
- `youtube`: Link für den Hinweis oben auf der Seite, in „Entstehung“ und im Footer. Zeigt auf den Kanal, bis die Video-URL eingetragen ist.
- `released: true` sobald `cmagnussen/blitzbild-app` öffentlich ist und das erste Release mit `Blitzbild.dmg` veröffentlicht wurde. Dann leitet `/download` temporär (302) auf `https://github.com/cmagnussen/blitzbild-app/releases/latest/download/Blitzbild.dmg` weiter.
- `notarized: true` sobald die App signiert und notarisiert ausgeliefert wird. Dann verschwindet der Hinweis zu „Dennoch öffnen“.
- `repo`, `dmg`, `caseStudy` anpassen, falls das App-Repository oder der Case auf christophmagnussen.com anders heißt.

Der Download kommt direkt von GitHub Releases. Ein eigenes Limit ist nicht nötig: GitHub begrenzt die Bandbreite für Release-Dateien nicht, und über Vercel läuft kein Byte der DMG.

## Bilder und Marke

- `public/app/`: echte Screenshots aus der App (Version 2.9) auf einem Mac, Ordner mit 47 Aufnahmen der Blackboat-Crew. Die Titelzeile zeigt bereits den neuen Namen.
- `public/sheet/`: verkleinerte Fotos für den analogen Kontaktbogen.
- `public/icon.svg`, `components/mark.tsx`: das Zeichen (drei Striche, der mittlere gelb, rot eingekreist wie die Auswahl auf dem Kontaktbogen). Das App-Icon zeichnet dieselbe Form (`Icon.swift` im App-Repository).
- `public/og.jpg`, `public/apple-icon.png`: Social-Vorschau und Home-Screen-Icon.

Christoph hat die Bilder mit den abgebildeten Personen für die Seite freigegeben.
