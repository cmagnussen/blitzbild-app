"use client";

/**
 * The hotkey film: real screenshots from Blitzbild, one per key press,
 * with the pressed key shown as an overlay the way screen recordings show
 * keystrokes. It plays once the window scrolls into view and loops; any
 * click on a step or a matching key on the keyboard (D, G, B, J, K, →)
 * takes over and pauses the loop. With reduced motion it does not autoplay.
 */

import Image from "next/image";
import { useCallback, useEffect, useRef, useState } from "react";
import { filmSteps } from "@/lib/site";
import { Keys } from "./keycap";

const STEP_MS = 2600;

export function HotkeyFilm() {
  const [i, setI] = useState(0);
  const [playing, setPlaying] = useState(false);
  const [pulse, setPulse] = useState(0);
  const ref = useRef<HTMLDivElement>(null);
  const inView = useRef(false);
  // Set once the visitor steers the film; scrolling back into view then does not restart it.
  const touched = useRef(false);

  const go = useCallback((n: number, byUser = false) => {
    setI((n + filmSteps.length) % filmSteps.length);
    setPulse((p) => p + 1);
    if (byUser) setPlaying(false);
  }, []);

  // Start when visible, unless the visitor prefers reduced motion.
  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const io = new IntersectionObserver(
      ([e]) => {
        inView.current = e.isIntersecting;
        if (e.isIntersecting && !reduce) setPlaying((p) => p || !touched.current);
        if (!e.isIntersecting) setPlaying(false);
      },
      { threshold: 0.4 },
    );
    io.observe(el);
    return () => io.disconnect();
  }, []);

  useEffect(() => {
    if (!playing) return;
    const t = window.setTimeout(() => go(i + 1), STEP_MS);
    return () => window.clearTimeout(t);
  }, [playing, i, go]);

  // "Probier's selbst": the app's own keys move the film while it is on screen.
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (!inView.current || e.altKey || e.ctrlKey) return;
      const target = e.target as HTMLElement | null;
      if (target && (target.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(target.tagName))) return;
      if (e.metaKey && e.key.toLowerCase() !== "k") return;
      if (e.key.toLowerCase() === "k" && !e.metaKey) return;
      const n = filmSteps.findIndex((s) => s.trigger?.includes(e.key));
      if (n < 0) return;
      e.preventDefault();
      touched.current = true;
      go(e.key === "ArrowRight" ? i + 1 : n, true);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [go, i]);

  const step = filmSteps[i];

  return (
    <div className="film" ref={ref}>
      <div className="film-window" aria-live="polite">
        {filmSteps.map((s, n) => (
          <Image
            key={s.frame}
            src={s.frame}
            alt={n === i ? `Blitzbild: ${s.label}. ${s.caption}` : ""}
            aria-hidden={n !== i}
            width={1289}
            height={920}
            sizes="(min-width: 1180px) 1100px, 94vw"
            priority={n === 0}
            className={`film-frame${n === i ? " is-on" : ""}`}
          />
        ))}
        <div className="film-hud" key={pulse}>
          <Keys keys={step.keys} tone="hud" />
          <span className="film-hud-label">{step.label}</span>
        </div>
      </div>

      <div className="film-bar">
        <ol className="film-steps" aria-label="Tastenfolge">
          {filmSteps.map((s, n) => (
            <li key={s.frame}>
              <button
                type="button"
                className={`film-step${n === i ? " is-on" : ""}`}
                aria-current={n === i ? "step" : undefined}
                aria-label={`${s.keys.join(" ")}: ${s.label}`}
                onClick={() => {
                  touched.current = true;
                  go(n, true);
                }}
              >
                <Keys keys={s.keys} />
                {n === i && playing && <span className="film-progress" key={`p${pulse}`} style={{ animationDuration: `${STEP_MS}ms` }} />}
              </button>
            </li>
          ))}
        </ol>
        <button
          type="button"
          className="film-play"
          onClick={() => {
            // A pause is a choice: scrolling back must not restart the film.
            touched.current = playing;
            setPlaying(!playing);
          }}
          aria-label={playing ? "Film anhalten" : "Film abspielen"}
        >
          {playing ? (
            <svg viewBox="0 0 16 16" aria-hidden="true"><rect x="4" y="3" width="3" height="10" rx="1" /><rect x="9" y="3" width="3" height="10" rx="1" /></svg>
          ) : (
            <svg viewBox="0 0 16 16" aria-hidden="true"><path d="M5 3.2v9.6a.6.6 0 0 0 .9.5l7.6-4.8a.6.6 0 0 0 0-1L5.9 2.7a.6.6 0 0 0-.9.5Z" /></svg>
          )}
        </button>
      </div>
      <p className="film-caption">{step.caption}</p>
    </div>
  );
}
