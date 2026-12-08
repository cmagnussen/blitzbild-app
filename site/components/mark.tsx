/**
 * The Blitzbild mark: three short diagonal bars, the middle one longer and in
 * cursor yellow, circled in red like the pick on a contact sheet. One clean,
 * slightly tilted ellipse of even weight, flat bars with square ends: the same
 * restrained language as the Blitztext mark. Icon.swift draws the same geometry.
 */
export const MARK = {
  /** Bar width, gap between bar centres, and bar lengths as a share of 512. */
  bar: 24,
  gap: 50,
  lengths: [0.15, 0.26, 0.15],
  /** The red pick: radii, stroke and tilt of one closed ellipse. */
  ring: { rx: 132, ry: 110, stroke: 13, tilt: -15 },
};

export function Mark({ size = 32, tile = true, accent = true }: { size?: number; tile?: boolean; accent?: boolean }) {
  const fg = tile ? "#f4f3ef" : "currentColor";
  const { bar, gap, lengths, ring } = MARK;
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
      <ellipse
        cx="256"
        cy="256"
        rx={ring.rx}
        ry={ring.ry}
        transform={`rotate(${ring.tilt} 256 256)`}
        fill="none"
        stroke={accent ? "#e0402f" : fg}
        strokeWidth={ring.stroke}
      />
    </svg>
  );
}
