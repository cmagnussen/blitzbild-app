# Open-Source-Preflight

Checkliste, bevor das Repository öffentlich wird. Vorbild ist Blitztext.

## Vor dem Umschalten auf öffentlich

- [x] `LICENSE`, `README.md`, `SECURITY.md`, `CONTRIBUTING.md`, `SUPPORT.md`, `CODE_OF_CONDUCT.md`, `TRADEMARKS.md` und `THIRD_PARTY_NOTICES.md` liegen im Hauptordner.
- [x] Secret-Scan über Arbeitsstand und komplette History ohne Treffer (Stand 7.12.2026).
- [x] Keine Dateien über 300 KB in der History.
- [x] Passwortgeschützter Tester-Download (`distribution/`) entfernt.
- [x] Status klar benannt: kostenlos, Open Source, ohne Gewähr, ohne zugesagten Support, kein Server.
- [x] Name, Logo und Fotos ausdrücklich nicht unter MIT.
- [x] Die History bleibt, wie sie ist. In vier Merge-Commits steht eine private Adresse, das ist bewusst so entschieden.
- [ ] Build-Workflow auf `main` grün.
- [ ] Unter GitHub › Settings › Emails „Keep my email addresses private“ einschalten, damit Merges im Browser die noreply-Adresse nutzen.

## Direkt nach dem Umschalten

Diese Schalter gibt es bei privaten Repos im aktuellen GitHub-Tarif nicht.

- [ ] Settings › Code security: Private vulnerability reporting, Dependabot alerts, Secret scanning und Push protection einschalten.
- [ ] Settings › Branches: `main` schützen, Pull Request und grünen Build-Check verlangen.
- [ ] Settings › Actions › General: Workflow permissions auf „Read repository contents“.
- [ ] About: Website auf `https://blitzbild.com`, Topics z. B. `macos`, `swift`, `swiftui`, `photography`, `contact-sheet`, `keyboard-first`.
- [ ] Release: `git tag v3.0.0 && git push origin v3.0.0`, den Entwurf unter Releases prüfen und veröffentlichen.
- [ ] Erst danach den PR mit `released: true` in `site/lib/site.ts` mergen, damit Download und GitHub-Link auf der Seite funktionieren.

## Später

- [ ] Developer-ID-Signatur und Notarisierung, dann `notarized: true` in `site/lib/site.ts`.
- [ ] Homebrew-Tap `cmagnussen/homebrew-tap` mit `packaging/homebrew/blitzbild.rb` anlegen.
- [ ] Video-URL in `site/lib/site.ts` (`youtube`) eintragen, sobald das Video online ist.
