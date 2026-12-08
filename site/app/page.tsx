import Image from "next/image";
import { AnalogSheet } from "@/components/analog-sheet";
import { CopyButton } from "@/components/copy-button";
import { HotkeyFilm } from "@/components/hotkey-film";
import { Keys } from "@/components/keycap";
import { Mark } from "@/components/mark";
import { faq, shortcutGroups, site } from "@/lib/site";

const BUILD = [
  "git clone https://github.com/cmagnussen/blitzbild-app.git",
  "cd blitzbild-app",
  "./build.sh",
  'open "build/Blitzbild.app"',
];

export default function Home() {
  return (
    <>
      <Nav />
      <main id="top">
        <Hero />
        <Idea />
        <HowItWorks />
        <Shortcuts />
        <TheApp />
        <Origin />
        <Privacy />
        <OpenSource />
        <Faq />
        <Closing />
      </main>
      <Footer />
    </>
  );
}

/* ------------------------------------------------------------------ */

function Wordmark() {
  return (
    <a href="#top" className="logo" aria-label="Blitzbild, nach oben">
      <Mark size={30} />
      <span className="logo-word">
        BLITZ
        <br />
        BILD
      </span>
    </a>
  );
}

function YouTubeIcon() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true" className="yt">
      <path
        fill="#ff0033"
        d="M23.5 6.2a3 3 0 0 0-2.1-2.1C19.5 3.6 12 3.6 12 3.6s-7.5 0-9.4.5A3 3 0 0 0 .5 6.2 31 31 0 0 0 0 12a31 31 0 0 0 .5 5.8 3 3 0 0 0 2.1 2.1c1.9.5 9.4.5 9.4.5s7.5 0 9.4-.5a3 3 0 0 0 2.1-2.1A31 31 0 0 0 24 12a31 31 0 0 0-.5-5.8Z"
      />
      <path fill="#fff" d="m9.6 15.6 6.3-3.6-6.3-3.6v7.2Z" />
    </svg>
  );
}

function GitHubIcon() {
  return (
    <svg viewBox="0 0 16 16" aria-hidden="true" className="gh">
      <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8Z" />
    </svg>
  );
}

function AppleIcon() {
  return (
    <svg viewBox="0 0 16 16" aria-hidden="true" className="apple">
      <path d="M11.18 8.5c-.02-1.68 1.37-2.49 1.43-2.53-.78-1.14-2-1.3-2.43-1.32-1.03-.1-2.02.61-2.54.61-.53 0-1.33-.6-2.19-.58-1.12.02-2.16.66-2.74 1.66-1.18 2.04-.3 5.05.84 6.7.56.81 1.22 1.71 2.09 1.68.84-.03 1.16-.54 2.17-.54 1.01 0 1.3.54 2.18.52.9-.01 1.47-.82 2.02-1.63.64-.93.9-1.84.91-1.89-.02 0-1.73-.66-1.74-2.68ZM9.52 3.56c.46-.56.77-1.33.69-2.1-.66.03-1.47.44-1.94 1-.42.49-.8 1.28-.7 2.03.74.06 1.49-.37 1.95-.93Z" />
    </svg>
  );
}

function DownloadButton({ size = "lg" }: { size?: "lg" | "sm" }) {
  const label = size === "lg" ? "Für macOS laden" : "Laden";
  if (!site.released) {
    return (
      <span className={`btn btn-primary btn-${size} is-pending`} aria-disabled="true" title="Der Download startet mit dem ersten öffentlichen Release">
        <AppleIcon />
        {label}
        <span className="btn-tag">bald</span>
      </span>
    );
  }
  return (
    <a className={`btn btn-primary btn-${size}`} href="/download">
      <AppleIcon />
      {label}
    </a>
  );
}

function RepoButton() {
  if (!site.released) {
    return (
      <span className="btn btn-ghost btn-lg is-pending" aria-disabled="true">
        <GitHubIcon />
        Code auf GitHub
        <span className="btn-tag">bald</span>
      </span>
    );
  }
  return (
    <a className="btn btn-ghost btn-lg" href={site.repo}>
      <GitHubIcon />
      Code auf GitHub
    </a>
  );
}

function Eyebrow({ n, children }: { n: string; children: React.ReactNode }) {
  return (
    <p className="eyebrow">
      <span className="eyebrow-n">{n}</span>
      {children}
    </p>
  );
}

function Nav() {
  return (
    <header className="nav">
      <div className="nav-inner">
        <Wordmark />
        <nav aria-label="Abschnitte" className="nav-links">
          <a href="#idee">Idee</a>
          <a href="#tasten">Tasten</a>
          <a href="#app">App</a>
          <a href="#privat">Privatsphäre</a>
          <a href="#open-source">Selbst bauen</a>
          <a href="#faq">FAQ</a>
        </nav>
        <div className="nav-end">
          {site.released && (
            <a href={site.repo} className="nav-icon" aria-label="Blitzbild auf GitHub">
              <GitHubIcon />
            </a>
          )}
          <DownloadButton size="sm" />
        </div>
      </div>
    </header>
  );
}

function Hero() {
  return (
    <section className="hero" id="laden">
      <div className="wrap hero-copy">
        <a className="pill pill-link" href={site.youtubeChannel}>
          <YouTubeIcon />
          Als Use Case für YouTube entstanden
          <span className="pill-more" aria-hidden="true">
            Zu meinem Kanal →
          </span>
        </a>
        <h1 className="h-hero">
          Bilder blitzschnell bewerten.
          <br />
          <span className="circled">
            Fertig.
            <svg viewBox="0 0 300 120" preserveAspectRatio="none" aria-hidden="true">
              <path d="M38 64C30 30 120 10 196 16c70 6 98 32 88 58-11 30-92 40-160 36C60 106 18 92 26 60 32 38 70 26 102 22" />
            </svg>
          </span>
        </h1>
        <p className="lede">
          Der schnelle Kontaktbogen für den Mac. Ein Ordner, alle Bilder auf einem Blatt, eine Entscheidung pro Tastendruck. Am Ende
          liegen die besten in einem eigenen Ordner.
        </p>
        <p className="hero-by">
          Ein Projekt von <a href={site.author}>Christoph Magnussen</a> und <a href={site.blackboat}>Blackboat</a>. Wir bauen solche
          Werkzeuge öffentlich, damit du deine eigenen bauen kannst.
        </p>
        <div className="cta-row">
          <DownloadButton />
          <RepoButton />
        </div>
        <p className="fine">
          Kostenlos · macOS 14 oder neuer · Apple Silicon und Intel · MIT-Lizenz
          {!site.released && <span className="fine-soon"> · Download und Quellcode erscheinen in Kürze</span>}
        </p>
      </div>
      <div className="wrap-wide">
        <HotkeyFilm />
        <p className="try">
          <span className="try-dot" aria-hidden="true" />
          Probier&apos;s selbst: <Keys keys={["D"]} /> <Keys keys={["G"]} /> <Keys keys={["B"]} /> oder <Keys keys={["J"]} /> drücken,
          solange das Fenster zu sehen ist. Echte Aufnahmen aus der App.
        </p>
      </div>
    </section>
  );
}

function Idea() {
  return (
    <section className="section section-idea" id="idee">
      <div className="wrap idea-head">
        <Eyebrow n="01">Die Idee</Eyebrow>
        <h2 className="h2">Ein Kontaktbogen wie früher. Nur in einem Blitz.</h2>
        <div className="idea-cols">
          <p>
            Früher haben Fotografen jeden Film einmal komplett aufs Fotopapier belichtet: alle Bilder klein auf einem Blatt, der
            Kontaktbogen. Mit Lupe und Fettstift wurde gesichtet, das Beste rot eingekreist und nur das vergrößert. Mich hat das immer
            fasziniert. Ein ganzer Film auf einem Blatt, und mit einem Kreis ist die Entscheidung gefallen.
          </p>
          <p>
            Heute fotografieren wir hundertmal mehr, aber das Aussuchen ist mühsamer geworden. Die Apps, die ich kenne, sind zum Verwalten
            gebaut: viel Maus, viele Klicks, wenig Tastatur. Blitzbild macht es andersherum. Ein Ordner, ein Blatt, eine Entscheidung pro
            Tastendruck. Die Maus kann liegen bleiben.
          </p>
        </div>
      </div>
      <div className="wrap-wide">
        <AnalogSheet />
      </div>
    </section>
  );
}

function HowItWorks() {
  const steps = [
    { keys: ["⌘", "O"], title: "Ordner auf", copy: "Ein Bildordner, ein Kontaktbogen. Alle Aufnahmen liegen sofort vor dir, ohne Import und ohne Mediathek." },
    { keys: ["P"], title: "Sichten", copy: "Pfeiltasten zum Gehen, Leertaste für die Großansicht. P übernimmt das Bild und springt zum nächsten." },
    { keys: ["E"], title: "Fertig", copy: "E kopiert die Originale deiner Auswahl in einen neuen Ordner. Bereit für das Fotobuch, die Agentur oder den Druck." },
  ];
  return (
    <section className="section" id="so-gehts">
      <div className="wrap">
        <Eyebrow n="02">So geht&apos;s</Eyebrow>
        <h2 className="h2">Drei Tasten. Kein Klicken durch Alben.</h2>
        <ol className="steps">
          {steps.map((s, n) => (
            <li key={s.title} className="step">
              <span className="step-big" aria-hidden="true">
                {n + 1}
              </span>
              <Keys keys={s.keys} />
              <h3>{s.title}</h3>
              <p>{s.copy}</p>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}

function Shortcuts() {
  return (
    <section className="section section-dark" id="tasten">
      <div className="wrap">
        <Eyebrow n="03">Die Tasten</Eyebrow>
        <h2 className="h2">34 Befehle. Jeder mit eigenem Kürzel.</h2>
        <p className="sub">
          Die wichtigsten liegen auf einer Taste. Den Rest findest du mit <Keys keys={["⌘", "K"]} tone="dark" />, auch per Suche nach der
          Taste selbst.
        </p>
        <div className="keys-grid">
          {shortcutGroups.map((g) => (
            <div key={g.title} className="keys-card">
              <h3>{g.title}</h3>
              <p className="keys-claim">{g.claim}</p>
              <ul>
                {g.items.map((it) => (
                  <li key={it.title}>
                    <Keys keys={it.keys} tone="dark" />
                    <span>{it.title}</span>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}

function TheApp() {
  const shots = [
    {
      src: "/app/09-grid-dg.webp",
      eyebrow: "Kontaktbogen",
      title: "Alles auf einen Blick.",
      copy: "Hoch- und Querformat im selben Raster, sortiert nach deinem Ranking. Diagonalen und goldener Schnitt auf jedem Bild, wenn du willst.",
    },
    {
      src: "/app/03-detail.webp",
      eyebrow: "Großansicht",
      title: "Eine zweite Meinung.",
      copy: "Ein Sprach-Bild-Modell bewertet die Komposition und sagt, was ihm fehlt. Lokal mit LM Studio oder mit deinem eigenen Schlüssel.",
    },
    {
      src: "/app/07-palette.webp",
      eyebrow: "Befehle",
      title: "Nie wieder Menüs suchen.",
      copy: "⌘K öffnet alle Befehle. Tipp den Namen oder die Taste, Enter führt aus.",
    },
    {
      src: "/app/08-book.webp",
      eyebrow: "Buchziel",
      title: "Ein Buch erzählt etwas.",
      copy: "Schreib auf, wovon dein Buch handeln soll. Beim Vergleich ähnlicher Aufnahmen zählt genau das.",
    },
  ];
  return (
    <section className="section" id="app">
      <div className="wrap">
        <Eyebrow n="04">Die App</Eyebrow>
        <h2 className="h2">Nativ, schnell, dunkel wie die Dunkelkammer.</h2>
        <p className="sub">Eine schlanke Mac-App in Swift. Gelb ist dein Bildcursor, Rot ist der Stift für den Best Shot.</p>
      </div>
      <div className="wrap-wide shots">
        {shots.map((s) => (
          <figure key={s.src} className="shot">
            <div className="shot-frame">
              <Image src={s.src} alt={`Blitzbild, ${s.eyebrow}: ${s.title}`} width={1289} height={920} sizes="(min-width: 960px) 540px, 94vw" />
            </div>
            <figcaption>
              <span className="shot-label">{s.eyebrow}</span>
              <strong>{s.title}</strong>
              <span>{s.copy}</span>
            </figcaption>
          </figure>
        ))}
      </div>
    </section>
  );
}

function Origin() {
  const steps = [
    {
      title: "Die Idee schleifen",
      copy: "Am Anfang steht kein Code, sondern ein klares Bild: ein Kontaktbogen wie früher, bedient mit der Tastatur. Diese Idee schärfe ich mit den Agenten, bis sie in einen Satz passt.",
    },
    {
      title: "Schnell ein Prototyp",
      copy: "Erst ein grobes Raster, das echte Bilder zeigt. Wenn sich das richtig anfühlt, lohnt sich der Rest. So früh wie möglich mit den eigenen Fotos testen.",
    },
    {
      title: "Durchbauen",
      copy: "Dann bis zur nativen Mac-App mit Kürzeln, Linien, Buchziel und KI als zweiter Meinung. Claude Code und Codex waren beide dabei. Was bleibt, entscheide ich.",
    },
  ];
  return (
    <section className="section section-paper" id="entstehung">
      <div className="wrap origin">
        <div>
          <Eyebrow n="05">Entstehung</Eyebrow>
          <h2 className="h2">Ein Wochenende, zwei Agenten, ein Werkzeug.</h2>
          <p className="sub">
            Blitzbild gehört zu den Apps, die wir bei Blackboat öffentlich bauen, so wie Blitztext. Diese hier ist für ein Video auf
            meinem YouTube-Kanal entstanden. Du kannst sie gern laden und nutzen. Vor allem soll sie dich anstoßen, dein eigenes Werkzeug
            zu bauen.
          </p>
          <p className="sub">
            Gebaut habe ich Blitzbild mit Claude Code und Codex. Ich verlasse mich selten auf nur einen Agenten. Es geht darum, die Idee fein
            zu schleifen, schnell einen ersten Prototyp hinzubekommen und das Ganze dann durchzubauen.
          </p>
          <div className="agents">
            <span className="agent">Claude Code</span>
            <span className="agent-plus" aria-hidden="true">
              +
            </span>
            <span className="agent">Codex</span>
          </div>
          <div className="origin-links">
            <a className="text-link" href={site.youtube}>
              Zum Video auf YouTube <span aria-hidden="true">→</span>
            </a>
            <a className="text-link" href={site.caseStudy}>
              Warum ich die App gebaut habe <span aria-hidden="true">→</span>
            </a>
          </div>
        </div>
        <ol className="origin-steps">
          {steps.map((s, n) => (
            <li key={s.title}>
              <span className="origin-n">{String(n + 1).padStart(2, "0")}</span>
              <div>
                <h3>{s.title}</h3>
                <p>{s.copy}</p>
              </div>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}

function Privacy() {
  return (
    <section className="section" id="privat">
      <div className="wrap privacy">
        <div>
          <Eyebrow n="06">Privatsphäre</Eyebrow>
          <h2 className="h2">Deine Bilder bleiben auf deinem Mac.</h2>
          <p className="sub">
            Sichten, Linien und die Bewertung mit Apple Vision laufen komplett auf dem Gerät. Es gibt kein Konto, keinen Blitzbild-Server und
            keine Telemetrie.
          </p>
          <ul className="chips">
            <li>Kein Account</li>
            <li>Kein Server</li>
            <li>Keine Telemetrie</li>
            <li>Schlüssel im Schlüsselbund</li>
          </ul>
        </div>
        <div className="flow">
          <p className="flow-title">Dein Mac · funktioniert offline</p>
          <ul>
            <li>
              <strong>Bildordner</strong>
              <span>Originale bleiben, wo sie sind</span>
            </li>
            <li>
              <strong>Apple Vision</strong>
              <span>Gesichter und Kanten auf den Linien</span>
            </li>
            <li>
              <strong>LM Studio</strong>
              <span>Sprach-Bild-Modell auf deinem Mac, optional</span>
            </li>
            <li>
              <strong>Buchziel und Auswahl</strong>
              <span>nur lokal gespeichert</span>
            </li>
          </ul>
          <p className="flow-out">Ins Internet geht nur das, und nur wenn du es willst:</p>
          <p className="flow-note">
            Mit OpenAI oder Claude und deinem eigenen API-Schlüssel gehen verkleinerte Vorschauen an diesen Anbieter, beim Buchvergleich
            zusätzlich dein Buchziel. Es gelten seine Preise und Bedingungen.
          </p>
        </div>
      </div>
    </section>
  );
}

const FIRST_PROMPT =
  "Erkläre mir dieses Repository, ohne etwas zu ändern. Folge einem Tastendruck von P im Kontaktbogen bis zur Datei im Auswahlordner und nenne zu jedem Schritt die Datei. Schlag mir danach eine kleine erste Änderung vor, die ich beim nächsten Sichten sofort merke.";

function OpenSource() {
  return (
    <section className="section section-paper" id="open-source">
      <div className="wrap">
        <Eyebrow n="07">Selbst bauen lernen</Eyebrow>
        <h2 className="h2">Nimm es. Bau es um.</h2>
        <p className="sub">
          Du kannst Blitzbild einfach laden und nutzen. Gebaut ist es aber auch zum Lernen: Der komplette Code liegt auf GitHub, damit du
          siehst, wie eine echte Mac-App von innen aussieht, und sie mit deinem KI-Coding-Tool umbaust. Vielleicht ist dein Engpass gar nicht
          das Fotobuch, sondern etwas ganz anderes.
        </p>
        <ol className="learn">
          <li>
            <span className="learn-n">1</span>
            <div>
              <h3>Repo holen</h3>
              <div className="snippet">
                <code>
                  {BUILD.slice(0, 2).map((l) => (
                    <span key={l}>
                      <span className="p">$ </span>
                      {l}
                      {"\n"}
                    </span>
                  ))}
                </code>
                <CopyButton text={BUILD.slice(0, 2).join("\n")} />
              </div>
            </div>
          </li>
          <li>
            <span className="learn-n">2</span>
            <div>
              <h3>In Claude Code oder Codex öffnen</h3>
              <div className="snippet">
                <code>
                  <span className="p">$ </span>claude{"   "}
                  <span className="c"># oder: codex</span>
                </code>
                <CopyButton text="claude" />
              </div>
              <p>Im Terminal im Ordner starten. Der Agent liest das Repo und fragt, bevor er etwas ändert.</p>
            </div>
          </li>
          <li>
            <span className="learn-n">3</span>
            <div>
              <h3>Verstehen lassen</h3>
              <div className="snippet snippet-prompt">
                <p>{FIRST_PROMPT}</p>
                <CopyButton text={FIRST_PROMPT} label="Prompt kopieren" />
              </div>
            </div>
          </li>
          <li>
            <span className="learn-n">4</span>
            <div>
              <h3>Anpassen und selbst bauen</h3>
              <p>
                Zum Beispiel ein neues Tastenkürzel in <code className="inline">Commands.swift</code>. Dann bauen, und deine eigene Version
                liegt im Ordner build. Dafür brauchst du Apples Command Line Tools (<code className="inline">xcode-select --install</code>).
              </p>
              <div className="snippet">
                <code>
                  {BUILD.slice(2).map((l) => (
                    <span key={l}>
                      <span className="p">$ </span>
                      {l}
                      {"\n"}
                    </span>
                  ))}
                </code>
                <CopyButton text={BUILD.slice(2).join("\n")} />
              </div>
            </div>
          </li>
        </ol>
        <a className="academy" href={site.academy}>
          <span className="academy-kicker">Blackboat Academy</span>
          <strong>Selbst mit KI bauen lernen, im Team oder allein.</strong>
          <span>
            Blitzbild und Blitztext sind Beispiele dafür, wie wir mit KI bauen und arbeiten. In der Academy zeigen wir, wie du das für deine
            eigenen Abläufe machst. <span aria-hidden="true">→</span>
          </span>
        </a>
        <div className="os-cards">
          <div>
            <h3>Nutzen, ändern, weitergeben</h3>
            <p>MIT-Lizenz. Privat wie beruflich, als Lernprojekt oder als Basis für dein eigenes Werkzeug.</p>
          </div>
          <div>
            <h3>Eigener Fork, eigener Name</h3>
            <p>Veröffentlichst du einen Fork, nimm eigenen Namen, eigenes Icon und eigene Bundle-ID und signiere selbst.</p>
          </div>
          <div>
            <h3>Ohne Gewähr</h3>
            <p>Ein Lernprojekt, keine offiziell unterstützte App. Keine Garantie, kein zugesagter Support, aber jedes Issue wird gelesen.</p>
          </div>
        </div>
        {!site.notarized && (
          <p className="note">
            <strong>Beim ersten Start:</strong> Die App ist noch nicht von Apple notarisiert. macOS fragt deshalb einmal nach. Öffne sie dann
            über Systemeinstellungen › Datenschutz &amp; Sicherheit › Dennoch öffnen. Ob du sie lädst, entscheidest du selbst: Die Nutzung
            erfolgt auf eigenes Risiko.
          </p>
        )}
      </div>
    </section>
  );
}

function Faq() {
  return (
    <section className="section" id="faq">
      <div className="wrap faq">
        <div>
          <Eyebrow n="08">FAQ</Eyebrow>
          <h2 className="h2">Gut zu wissen.</h2>
        </div>
        <div className="faq-list">
          {faq.map((f) => (
            <details key={f.q}>
              <summary>{f.q}</summary>
              <p>{f.a}</p>
            </details>
          ))}
        </div>
      </div>
    </section>
  );
}

function Closing() {
  return (
    <section className="closing">
      <div className="wrap closing-inner">
        <Mark size={72} />
        <h2 className="h2">Dein nächstes Fotobuch fängt mit einem Ordner an.</h2>
        <p className="hero-by">
          Ein Projekt von <a href={site.author}>Christoph Magnussen</a> und <a href={site.blackboat}>Blackboat</a>. Wir bauen solche
          Werkzeuge öffentlich, damit du deine eigenen bauen kannst.
        </p>
        <div className="cta-row">
          <DownloadButton />
          <RepoButton />
        </div>
      </div>
    </section>
  );
}

function Footer() {
  const year = 2026;
  return (
    <footer className="footer">
      <div className="wrap">
        <div className="footer-top">
          <div className="footer-brand">
            <Wordmark />
            <p>
              Bilder blitzschnell bewerten. Fertig. Der schnelle Kontaktbogen für den Mac. Ein Open-Source-Projekt von Blackboat, gebaut
              von <a href={site.author}>Christoph Magnussen</a> für seinen <a href={site.youtubeChannel}>YouTube-Kanal</a>, mit Claude Code und
              Codex.
            </p>
          </div>
          <nav aria-label="Blitzbild" className="footer-col">
            <h3>Blitzbild</h3>
            <a href="/download">Download</a>
            <a href={site.repo}>GitHub</a>
            <a href={site.issues}>Feedback und Fehler</a>
            <a href={site.caseStudy}>Der Case</a>
            <a href={site.youtube}>Das Video</a>
          </nav>
          <nav aria-label="Blackboat" className="footer-col">
            <h3>Blackboat</h3>
            <a href={site.blackboat}>blackboat.com</a>
            <a href={site.academy}>Academy</a>
            <a href={site.blitztext}>Blitztext</a>
          </nav>
          <nav aria-label="Rechtliches" className="footer-col">
            <h3>Rechtliches</h3>
            <a href={site.imprint}>Impressum</a>
            <a href={site.privacy}>Datenschutz</a>
            <a href={`${site.repo}/blob/main/LICENSE`}>MIT-Lizenz</a>
          </nav>
        </div>
        <div className="footer-legal">
          <div>
            <h3>Anbieter</h3>
            <p>Anbieter von blitzbild.com und der offiziellen Blitzbild-Versionen ist die {site.provider}. Alle Angaben stehen im Impressum.</p>
          </div>
          <div>
            <h3>Ohne Gewähr</h3>
            <p>
              Blitzbild ist ein Lernprojekt und keine offiziell unterstützte App. Ob du sie lädst und nutzt, entscheidest du selbst. Wir
              stellen sie kostenlos und ohne Gewähr bereit, ohne zugesagte Funktionen, Verfügbarkeit oder Support. Es gilt die MIT-Lizenz.
              Gesetzlich zwingende Haftung bleibt unberührt, etwa bei Vorsatz, grober Fahrlässigkeit oder Verletzung von Leben, Körper und
              Gesundheit.
            </p>
          </div>
          <div>
            <h3>Offizielle Quellen</h3>
            <p>
              Offizielle Versionen gibt es nur über diese Seite und das Repository cmagnussen/blitzbild-app. Forks und Apps anderer
              Anbieter, auch mit ähnlichem Namen, stammen nicht von uns. Für sie ist der jeweilige Anbieter verantwortlich.
            </p>
          </div>
        </div>
        <p className="footer-copy">
          © {year} Blackboat Internet GmbH. Der Code ist Open Source unter MIT-Lizenz, Name, Logo und Fotos von Blitzbild sind nicht
          Teil der Lizenz.
        </p>
      </div>
    </footer>
  );
}
