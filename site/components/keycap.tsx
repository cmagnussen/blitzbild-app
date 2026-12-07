export function Keycap({ k, tone = "light" }: { k: string; tone?: "light" | "dark" | "hud" }) {
  return (
    <kbd className={`kc kc-${tone}${k.length > 1 && k !== "⌘" ? " kc-wide" : ""}`} aria-label={keyName(k)}>
      {k}
    </kbd>
  );
}

export function Keys({ keys, tone }: { keys: string[]; tone?: "light" | "dark" | "hud" }) {
  return (
    <span className="keys">
      {keys.map((k) => (
        <Keycap key={k} k={k} tone={tone} />
      ))}
    </span>
  );
}

function keyName(k: string) {
  const names: Record<string, string> = {
    "␣": "Leertaste",
    "←": "Pfeil links",
    "→": "Pfeil rechts",
    "↑": "Pfeil hoch",
    "↓": "Pfeil runter",
    "⌘": "Befehlstaste",
    "−": "Minus",
    "+": "Plus",
  };
  return names[k] ?? k;
}
