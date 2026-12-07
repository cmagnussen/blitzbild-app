/**
 * The Blitzbild mark: three short diagonal bars, the middle one longer and in
 * cursor yellow, circled in red like the pick on a contact sheet. Flat bars
 * with square ends, the same restrained language as the Blitztext mark.
 * The app icon draws the same geometry (Icon.swift in the app repository).
 */
export const MARK = {
  /** Bar width, gap between bar centres, and bar lengths as a share of 512. */
  bar: 26,
  gap: 24 * 2.1,
  lengths: [0.15, 0.26, 0.15],
  /** The grease-pencil loop: radii, stroke, tilt, start angle, turns, outward drift. */
  loop: { rx: 124, ry: 104, stroke: 16, tilt: -15, start: -60, turns: 1.08, grow: 0.1 },
};

/** A loop of a little more than one turn that drifts outward, so the ends overlap. */
export function loopPath() {
  const { rx, ry, tilt, start, turns, grow } = MARK.loop;
  const n = 120;
  const rot = (tilt * Math.PI) / 180;
  const pts: string[] = [];
  for (let i = 0; i <= n; i++) {
    const f = i / n;
    const t = (start * Math.PI) / 180 + 2 * Math.PI * turns * f;
    const k = 1 - grow / 2 + grow * f;
    const x = rx * k * Math.cos(t);
    const y = ry * k * Math.sin(t);
    pts.push(`${(256 + x * Math.cos(rot) - y * Math.sin(rot)).toFixed(1)} ${(256 + x * Math.sin(rot) + y * Math.cos(rot)).toFixed(1)}`);
  }
  return `M${pts.join("L")}`;
}

export function Mark({ size = 32, tile = true, accent = true }: { size?: number; tile?: boolean; accent?: boolean }) {
  const fg = tile ? "#f4f3ef" : "currentColor";
  const { bar, gap, lengths, loop } = MARK;
  const r = Math.SQRT1_2;
  const bars = lengths.map((len, i) => {
    const off = (i - 1) * gap;
    const cx = 256 + r * off;
    const cy = 256 + r * off;
    const h = (len * 512) / 2;
    return { x1: cx - r * h, y1: cy + r * h, x2: cx + r * h, y2: cy - r * h, hl: i === 1 };
  });
  return (
    <svg viewBox="0 0 512 512" width={size} height={size} aria-hidden="true" className="mark">
      {tile && <rect width="512" height="512" rx="112" fill="#0b0b0b" />}
      {bars.map(({ hl, ...line }, i) => (
        <line key={i} {...line} stroke={hl && accent ? "#ffcf1f" : fg} strokeWidth={bar} strokeLinecap="butt" />
      ))}
      <path
        d={loopPath()}
        fill="none"
        stroke={accent ? "#e0402f" : fg}
        strokeWidth={loop.stroke}
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}
