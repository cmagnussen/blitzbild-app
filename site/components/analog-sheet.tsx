import Image from "next/image";
import { Reveal } from "./reveal";

/**
 * A contact sheet as photographers knew it: four strips of film laid on one
 * sheet of paper, frame numbers on the edge, the best frame circled with a
 * red grease pencil. Uses the first 24 photos of the real test folder;
 * portrait frames lie sideways, as they do on film.
 */
const ROLL = [
  "06127", "06133", "06136", "06160", "06282", "06293",
  "06297", "06300", "06307", "06309", "06312", "06318",
  "06322", "06323", "06326", "06331", "06338", "06340",
  "06344", "06348", "06354", "06355", "06361", "06362",
];
const BEST = "06133";
const TICKS = new Set(["06297", "06326", "06355"]);

export function AnalogSheet() {
  const strips = [0, 1, 2, 3].map((r) => ROLL.slice(r * 6, r * 6 + 6));
  return (
    <Reveal className="sheet">
      <div className="sheet-paper">
        <div className="sheet-head" aria-hidden="true">
          <span>ROLLE 1 · BLACKBOAT</span>
          <span>24 AUFNAHMEN</span>
        </div>
        {strips.map((strip, r) => (
          <div className="sheet-strip" key={r}>
            {strip.map((n, i) => {
              const frame = r * 6 + i + 1;
              return (
                <figure key={n} className={`sheet-frame${n === BEST ? " is-best" : ""}`}>
                  <span className="sheet-edge" aria-hidden="true">
                    {frame}
                    <i>▸</i>
                    {frame}A
                  </span>
                  <Image src={`/sheet/${n}.webp`} alt="" width={360} height={240} sizes="(min-width: 1100px) 160px, 15vw" />
                  {n === BEST && (
                    <svg viewBox="0 0 200 140" preserveAspectRatio="none" className="grease grease-circle" aria-hidden="true">
                      <path d="M30 78C14 40 70 10 122 12c52 2 74 30 66 62-9 34-70 50-120 42C30 110 8 92 18 64 25 44 54 28 84 22" />
                    </svg>
                  )}
                  {TICKS.has(n) && (
                    <svg viewBox="0 0 40 40" className="grease grease-tick" aria-hidden="true">
                      <path d="M8 22l8 9L33 9" />
                    </svg>
                  )}
                </figure>
              );
            })}
          </div>
        ))}
      </div>
      <p className="sheet-caption">
        So sah Auswahl früher aus: ein ganzer Film auf einem Blatt, Lupe drauf, der beste Moment rot eingekreist. Hier mit den ersten 24
        Aufnahmen aus unserem Testordner.
      </p>
    </Reveal>
  );
}
