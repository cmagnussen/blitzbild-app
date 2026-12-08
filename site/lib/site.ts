/**
 * Everything that changes when Blitzbild goes public lives here.
 *
 * The app repository moves from magstack/contact-sheet to
 * cmagnussen/blitzbild-app (same pattern as blitztext-app). Until Christoph makes it public and publishes the
 * first release, `released` stays false: download and GitHub buttons render as
 * "erscheint in Kürze" and /download points back to this page instead of a
 * GitHub 404. Flip it to true in the same commit that goes live.
 */
export const site = {
  released: true,
  /** The app is ad hoc signed for now, so Gatekeeper asks once on first launch. */
  notarized: false,
  domain: "https://blitzbild.com",
  repo: "https://github.com/cmagnussen/blitzbild-app",
  /** GitHub serves the newest release asset under a stable name. */
  dmg: "https://github.com/cmagnussen/blitzbild-app/releases/latest/download/Blitzbild.dmg",
  version: "3.0",
  author: "https://www.christophmagnussen.com",
  /** The episode Blitzbild was built for, published 2026-12-08. */
  youtube: "https://www.youtube.com/watch?v=FgtLevD5Zlg",
  youtubeChannel: "https://www.youtube.com/@christophmagnussen",
  caseStudy: "https://www.christophmagnussen.com/blitzbild",
  issues: "https://github.com/cmagnussen/blitzbild-app/issues",
  /** Same provider and legal pages as blitztext.de. */
  provider: "Blackboat Internet GmbH, Weidenallee 10b, 20357 Hamburg",
  imprint: "https://www.blackboat.com/impressum",
  privacy: "https://www.blackboat.com/datenschutz",
  academy: "https://www.blackboat.com/academy",
  blackboat: "https://www.blackboat.com/",
  blitztext: "https://blitztext.de",
};

export type Shortcut = { keys: string[]; title: string; copy?: string };

/**
 * Keys and wording follow Commands.swift in the app repository. 34 commands
 * have their own shortcut; ⌘K lists them all inside the app.
 */
export const shortcutGroups: { title: string; claim: string; items: Shortcut[] }[] = [
  {
    title: "Sichten",
    claim: "Eine Entscheidung pro Tastendruck.",
    items: [
      { keys: ["←", "→"], title: "Bild für Bild" },
      { keys: ["↑", "↓"], title: "Eine Reihe weiter" },
      { keys: ["␣"], title: "Großansicht auf und zu" },
      { keys: ["P"], title: "Auswählen und weiter" },
      { keys: ["X"], title: "Auswahl umschalten" },
      { keys: ["H"], title: "Aussortieren" },
      { keys: ["Z"], title: "Zurückholen" },
      { keys: ["S"], title: "Nur die Auswahl zeigen" },
    ],
  },
  {
    title: "Komposition",
    claim: "Die Linien, nach denen Fotografen schauen.",
    items: [
      { keys: ["D"], title: "Diagonalen" },
      { keys: ["G"], title: "Goldener Schnitt" },
      { keys: ["R"], title: "Drehen" },
      { keys: ["U"], title: "Kopfüber betrachten" },
      { keys: ["+", "−"], title: "Größer und kleiner" },
    ],
  },
  {
    title: "Fürs Buch",
    claim: "Vom Ordner zur fertigen Auswahl.",
    items: [
      { keys: ["B"], title: "Best Shot einkreisen" },
      { keys: ["V"], title: "Mit dem Best Shot vergleichen" },
      { keys: ["J"], title: "Buchziel festlegen" },
      { keys: ["M"], title: "Variante markieren" },
      { keys: ["C"], title: "Varianten vergleichen" },
      { keys: ["E"], title: "Auswahl in neuen Ordner" },
    ],
  },
  {
    title: "Zweite Meinung",
    claim: "KI sortiert vor. Du entscheidest.",
    items: [
      { keys: ["⌘", "0"], title: "Ohne KI sichten" },
      { keys: ["⌘", "1"], title: "Apple Vision, auf dem Mac" },
      { keys: ["⌘", "2"], title: "LM Studio, lokal" },
      { keys: ["⌘", "3"], title: "OpenAI, eigener Schlüssel" },
      { keys: ["⌘", "4"], title: "Claude, eigener Schlüssel" },
      { keys: ["K"], title: "Nach Ranking sortieren" },
    ],
  },
];

/**
 * Hotkey film: real screenshots from the app, version 2.9 on Christoph's Mac
 * with the folder "Bilder" (47 photos of the Blackboat crew), one per key
 * press. Taken before the rename; only the window title was changed from
 * "Contact Sheet" to "Blitzbild" to match the renamed build.
 */
export type FilmStep = { frame: string; keys: string[]; label: string; caption: string; trigger?: string[] };

export const filmSteps: FilmStep[] = [
  {
    frame: "/app/01-grid.webp",
    keys: ["⌘", "O"],
    label: "Ordner öffnen",
    caption: "Alle Bilder liegen vor dir wie auf einem Kontaktbogen. Der gelbe Rahmen ist dein Bildcursor.",
  },
  {
    frame: "/app/02-grid-right.webp",
    keys: ["→"],
    label: "Nächstes Bild",
    caption: "Mit den Pfeiltasten durch den Bogen. Keine Maus, kein Warten auf Vorschauen.",
    trigger: ["ArrowRight"],
  },
  {
    frame: "/app/03-detail.webp",
    keys: ["␣"],
    label: "Großansicht",
    caption: "Leertaste, und das Bild ist groß. Darunter die zweite Meinung des Modells, wenn du eins nutzt.",
  },
  {
    frame: "/app/04-detail-d.webp",
    keys: ["D"],
    label: "Diagonalen",
    caption: "D legt die Diagonalen über das Bild. Liegen Gesichter und Kanten darauf, trägt das Bild.",
    trigger: ["d", "D"],
  },
  {
    frame: "/app/05-detail-dg.webp",
    keys: ["G"],
    label: "Goldener Schnitt",
    caption: "G ergänzt den goldenen Schnitt. Beide Linien bleiben, bis du sie wieder ausblendest.",
    trigger: ["g", "G"],
  },
  {
    frame: "/app/06-best.webp",
    keys: ["B"],
    label: "Best Shot",
    caption: "B kreist dein bestes Bild ein, wie früher mit dem roten Stift auf dem Kontaktbogen.",
    trigger: ["b", "B"],
  },
  {
    frame: "/app/07-palette.webp",
    keys: ["⌘", "K"],
    label: "Alle Befehle",
    caption: "⌘K zeigt alle 34 Befehle mit ihrem Kürzel. Tippen, Enter, fertig.",
    trigger: ["k", "K"],
  },
  {
    frame: "/app/08-book.webp",
    keys: ["J"],
    label: "Buchziel",
    caption: "Jedes Buch bekommt ein Ziel. Daran misst sich der Vergleich ähnlicher Aufnahmen.",
    trigger: ["j", "J"],
  },
  {
    frame: "/app/09-grid-dg.webp",
    keys: ["␣"],
    label: "Zurück zum Bogen",
    caption: "Die Linien bleiben an. So siehst du auf einen Blick, welche Aufnahmen die Komposition treffen.",
  },
];

export const faq: { q: string; a: string }[] = [
  {
    q: "Was kostet Blitzbild?",
    a: "Nichts. Die App ist Open Source unter der MIT-Lizenz. Du kannst sie laden, nutzen, ändern und weitergeben.",
  },
  {
    q: "Auf welchem Mac läuft sie?",
    a: "Ab macOS 14 Sonoma, auf Apple Silicon und auf Intel. Die App ist nativ in Swift gebaut und klein genug, um schnell zu starten.",
  },
  {
    q: "Verlassen meine Bilder den Mac?",
    a: "Nicht, solange du ohne KI, mit Apple Vision oder mit LM Studio arbeitest. Nur wenn du OpenAI oder Claude mit deinem eigenen Schlüssel wählst, gehen verkleinerte Vorschauen an diesen Anbieter, beim Buchvergleich zusätzlich dein Buchziel.",
  },
  // Only while the release is not notarized; disappears with notarized: true.
  ...(site.notarized
    ? []
    : [
        {
          q: "Warum fragt macOS beim ersten Öffnen nach?",
          a: "Blitzbild ist noch nicht von Apple notarisiert. Beim ersten Start öffnest du die App einmal über Systemeinstellungen › Datenschutz & Sicherheit › Dennoch öffnen. Wer lieber selbst baut, nimmt den Weg über den Quellcode.",
        },
      ]),
  {
    q: "Brauche ich KI dafür?",
    a: "Nein. Mit ⌘0 sichtest du ganz ohne Modell. Die KI ist eine zweite Meinung, die vorsortiert. Die Auswahl triffst du.",
  },
  {
    q: "Wer ist auf den Beispielbildern?",
    a: "Die Blackboat-Crew an einem gemeinsamen Arbeitstag. Mit genau diesen Bildern ist die App entstanden und getestet worden.",
  },
  {
    q: "Warum heißt die App Blitzbild?",
    a: "Weil sie für Fotos macht, was Blitztext für Sprache macht: aus viel Rohmaterial schnell das Richtige herausholen.",
  },
  {
    q: "Muss ich die App laden?",
    a: "Nein. Ob du Blitzbild lädst und nutzt, entscheidest du selbst. Du kannst auch nur in den Code schauen oder dir deine eigene Version bauen. Die Nutzung erfolgt auf eigenes Risiko und ohne Gewähr.",
  },
  {
    q: "Gibt es Support?",
    a: "Blitzbild ist ein Lernprojekt und keine offiziell unterstützte App. Es gibt keine Garantie und keinen zugesagten Support. Fehler und Ideen gern als Issue auf GitHub, wir lesen jedes.",
  },
  {
    q: "Setzt diese Seite Cookies?",
    a: "Nein. Kein Tracking, keine Analytics, keine Schriften von fremden Servern. Der Download kommt direkt von GitHub, dort gelten die Datenschutzhinweise von GitHub.",
  },
];
