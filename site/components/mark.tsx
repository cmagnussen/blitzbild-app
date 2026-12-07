/**
 * The Blitzbild mark: a viewfinder (four corner brackets) around three rising
 * strokes. Same stroke language as the Blitztext mark, its own picture.
 * The app icon draws the same geometry (Icon.swift in the app repository).
 */
export function Mark({ size = 32, tile = true, accent = true }: { size?: number; tile?: boolean; accent?: boolean }) {
  const fg = tile ? "#f4f3ef" : "currentColor";
  const sw = 34;
  const r = Math.SQRT1_2;
  const gap = sw * 1.75;
  const bars = [0.3, 0.44, 0.3].map((len, i) => {
    const off = (i - 1) * gap;
    const cx = 256 + r * off;
    const cy = 256 + r * off;
    const h = (len * 512) / 2;
    return { x1: cx - r * h, y1: cy + r * h, x2: cx + r * h, y2: cy - r * h, hl: i === 1 };
  });
  const a = 102.4;
  const b = 409.6;
  const l = 66.56;
  return (
    <svg viewBox="0 0 512 512" width={size} height={size} aria-hidden="true" className="mark">
      {tile && <rect width="512" height="512" rx="112" fill="#18171a" />}
      <g fill="none" stroke={fg} strokeWidth={sw * 0.62} strokeLinecap="round" strokeLinejoin="round">
        <path d={`M${a} ${a + l}V${a}H${a + l}`} />
        <path d={`M${b} ${a + l}V${a}H${b - l}`} />
        <path d={`M${a} ${b - l}V${b}H${a + l}`} />
        <path d={`M${b} ${b - l}V${b}H${b - l}`} />
      </g>
      {bars.map(({ hl, ...line }, i) => (
        <line
          key={i}
          {...line}
          stroke={hl && accent ? "#ffcf1f" : fg}
          strokeWidth={sw}
          strokeLinecap="round"
        />
      ))}
    </svg>
  );
}
