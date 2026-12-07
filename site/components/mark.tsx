/**
 * The Blitzbild mark: a viewfinder (four corner brackets) around three short
 * diagonal bars, the middle one longer and in cursor yellow. Flat bars with
 * square ends, the same restrained language as the Blitztext mark.
 * The app icon draws the same geometry (Icon.swift in the app repository).
 */
export const MARK = {
  /** Bracket corners and arm length, on a 512 grid. */
  a: 140,
  b: 372,
  arm: 52,
  bracket: 17,
  /** Bar width, gap between bar centres, and bar lengths as a share of 512. */
  bar: 27,
  gap: 27 * 2.15,
  lengths: [0.17, 0.28, 0.17],
};

export function Mark({ size = 32, tile = true, accent = true }: { size?: number; tile?: boolean; accent?: boolean }) {
  const fg = tile ? "#f4f3ef" : "currentColor";
  const { a, b, arm, bracket, bar, gap, lengths } = MARK;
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
      <g fill="none" stroke={fg} strokeWidth={bracket} strokeLinecap="butt" strokeLinejoin="miter">
        <path d={`M${a} ${a + arm}V${a}H${a + arm}`} />
        <path d={`M${b} ${a + arm}V${a}H${b - arm}`} />
        <path d={`M${a} ${b - arm}V${b}H${a + arm}`} />
        <path d={`M${b} ${b - arm}V${b}H${b - arm}`} />
      </g>
      {bars.map(({ hl, ...line }, i) => (
        <line key={i} {...line} stroke={hl && accent ? "#ffcf1f" : fg} strokeWidth={bar} strokeLinecap="butt" />
      ))}
    </svg>
  );
}
