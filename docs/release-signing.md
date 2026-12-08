# Signieren und notarisieren

Ohne Secrets baut die Release-Action wie bisher eine ad hoc signierte App, und
macOS fragt beim ersten Start nach. Sobald die Secrets unten im Repository
liegen, signiert `.github/workflows/release.yml` automatisch mit Developer ID,
notarisiert DMG und ZIP bei Apple und heftet das Ticket an (staple). Am Code
muss dafür nichts mehr geändert werden.

## 1. Voraussetzungen

- Mitgliedschaft im **Apple Developer Program** (99 € im Jahr), entweder
  persönlich oder als Organisation (Blackboat). Der Name auf dem Zertifikat
  steht später in der Signatur, z. B. „Developer ID Application: Blackboat
  Internet GmbH (TEAMID)“.
- Nur die **Account Holder**-Rolle darf ein Developer-ID-Zertifikat anlegen.

## 2. Developer-ID-Zertifikat als .p12

1. Xcode › Settings › Accounts › Team wählen › **Manage Certificates…** ›
   „+“ › **Developer ID Application**. (Alternativ auf developer.apple.com ›
   Certificates mit einer CSR aus der Schlüsselbundverwaltung.)
2. Schlüsselbundverwaltung › Anmeldung › Meine Zertifikate ›
   „Developer ID Application: …“ samt privatem Schlüssel markieren ›
   **Exportieren…** als `.p12` mit einem neuen Passwort.
3. Für das Secret als Base64 kopieren:
   `base64 -i DeveloperID.p12 | pbcopy`

## 3. Zugang für die Notarisierung (eine Variante reicht)

**A, empfohlen: App Store Connect API Key.** Läuft nicht ab und hängt an
keinem persönlichen Konto.
App Store Connect › Benutzer und Zugriff › Integrationen › App Store Connect
API › Team-Schlüssel › „+“, Rolle **Developer**. Die `.p8` lässt sich nur
einmal laden. Key ID und Issuer ID stehen auf derselben Seite.
`base64 -i AuthKey_XXXXXXXXXX.p8 | pbcopy`

**B: Apple ID mit app-spezifischem Passwort.**
account.apple.com › Anmeldung und Sicherheit › App-spezifische Passwörter.
Team ID steht auf developer.apple.com › Account › Membership details.

## 4. Secrets eintragen

GitHub › cmagnussen/blitzbild-app › Settings › Secrets and variables ›
Actions › **New repository secret**:

| Secret | Inhalt | Pflicht |
|---|---|---|
| `MACOS_CERTIFICATE_P12` | Base64 der .p12 | ja |
| `MACOS_CERTIFICATE_PASSWORD` | Passwort der .p12 | ja |
| `DEVELOPER_ID_IDENTITY` | „Developer ID Application: Name (TEAMID)“ | nein, wird sonst erkannt |
| `APPLE_API_KEY_P8` | Base64 der .p8 | Variante A |
| `APPLE_API_KEY_ID` | Key ID | Variante A |
| `APPLE_API_ISSUER_ID` | Issuer ID | Variante A |
| `APPLE_ID` | E-Mail des Apple-Kontos | Variante B |
| `APPLE_TEAM_ID` | 10-stellige Team ID | Variante B |
| `APPLE_APP_PASSWORD` | app-spezifisches Passwort | Variante B |

Oder per Terminal: `gh secret set MACOS_CERTIFICATE_P12 < DeveloperID.p12.b64`

## 5. Erste notarisierte Version (3.0.1)

1. `CFBundleShortVersionString` und `CFBundleVersion` in `Info.plist` auf
   3.0.1 erhöhen, `packaging/release-notes.md` anpassen, mergen.
2. Actions › Release › Run workflow. Im Log muss am Ende
   „notarisiert: true“ und zweimal „accepted“ von `spctl` stehen.
3. Draft unter Releases prüfen und veröffentlichen.
4. In `site/lib/site.ts` `notarized: true` setzen. Damit verschwinden der
   Gatekeeper-Hinweis im Download-Bereich und die FAQ-Frage dazu.
5. Homebrew-Cask auf 3.0.1 heben (siehe `packaging/homebrew/README.md`).
