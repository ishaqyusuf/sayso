import { useEffect, useRef, useState } from "react";

import { DictationDemo, EMAIL_SCRIPT, finalText, type DemoPhase } from "@/lib/dictation-demo";
import { formatCount } from "@/hooks/use-repo-stats";
import { REPO_URL } from "@/lib/repo";

import { ReplayIcon, StarIcon } from "./icons";

const GLYPH: Record<DemoPhase, "idle" | "listening" | "processing"> = {
  idle: "idle",
  listening: "listening",
  finishing: "processing",
  done: "idle",
};
const LABEL: Record<DemoPhase, string> = { idle: "Idle", listening: "Listening", finishing: "Finishing", done: "Typed" };

export function Hero({ stars, onPhase }: { stars: number; onPhase: (phase: DemoPhase) => void }) {
  return (
    <section className="pt-7 md:pt-11" id="top" aria-labelledby="hero-title">
      <div className="wrap mb-6.5 grid items-end gap-x-14 gap-y-5.5 md:mb-9 lg:grid-cols-[minmax(0,1fr)_auto]">
        <h1
          id="hero-title"
          className="col-span-full text-[clamp(40px,11.4vw,52px)] leading-none font-semibold tracking-[-0.04em] md:text-[clamp(42px,4.7vw,68px)] md:tracking-[-0.035em]"
        >
          Double&#8209;tap&nbsp;⌘. Talk. Watch&nbsp;it&nbsp;type.
        </h1>
        <p className="max-w-[40em] text-base leading-[1.55] text-fg-2 md:text-[17.5px]">
          Sayso is free, open-source dictation for macOS. Whisper runs on your Mac and types your words into whatever
          app has the cursor, about 1.5 seconds behind your voice. The audio never leaves the machine.
        </p>
        <div className="grid gap-3 max-md:justify-items-stretch lg:justify-items-end">
          <div className="flex flex-wrap gap-3">
            <a className="btn btn-primary max-md:flex-[1_1_100%]" href="#install">
              Build from source
            </a>
            <a className="btn btn-ghost max-md:flex-[1_1_100%]" href={REPO_URL}>
              <StarIcon />
              Star on GitHub <span className="btn-count">{formatCount(stars)}</span>
            </a>
          </div>
          <p className="text-sm text-fg-3">Signed download coming soon. macOS 14+ on Apple Silicon.</p>
        </div>
      </div>
      <div className="wrap">
        <Stage onPhase={onPhase} />
      </div>
    </section>
  );
}

function Stage({ onPhase }: { onPhase: (phase: DemoPhase) => void }) {
  const typedRef = useRef<HTMLSpanElement>(null);
  const hudRef = useRef<HTMLDivElement>(null);
  const demoRef = useRef<DictationDemo | null>(null);
  const [phase, setPhase] = useState<DemoPhase>("idle");
  const [typedWords, setTypedWords] = useState(0);
  const [down, setDown] = useState<"left" | "right" | null>(null);
  const onPhaseRef = useRef(onPhase);
  onPhaseRef.current = onPhase;

  useEffect(() => {
    const hud = hudRef.current;
    const typed = typedRef.current;
    if (!hud || !typed) return;
    const q = (s: string) => hud.querySelector<HTMLElement>(s)!;
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const keyTimers: ReturnType<typeof setTimeout>[] = [];

    const demo = new DictationDemo(
      {
        typed,
        hud,
        hudConfirmed: q(".sd-hud__confirmed"),
        hudTentative: q(".sd-hud__tentative"),
        hudMessage: q(".sd-hud__msg"),
        hudTime: q(".sd-hud__time"),
        bars: Array.from(hud.querySelectorAll<HTMLElement>(".sd-hud__bars i")),
      },
      EMAIL_SCRIPT,
      {
        onPhase: (p) => {
          setPhase(p);
          onPhaseRef.current(p);
        },
        onTypedWords: setTypedWords,
        onTrigger: (kind) => {
          if (reduce) return;
          const key = kind === "stop" ? "right" : "left";
          // double tap: down, up, down, up
          [0, 120, 210, 330].forEach((ms, i) =>
            keyTimers.push(setTimeout(() => setDown(i % 2 === 0 ? key : null), ms)),
          );
        },
      },
    );
    demoRef.current = demo;

    if (reduce) {
      demo.showFinal();
    } else {
      // start once the stage is on screen
      const io = new IntersectionObserver((entries) => {
        if (entries.some((e) => e.isIntersecting)) {
          io.disconnect();
          demo.play();
        }
      });
      io.observe(hud);
      return () => {
        io.disconnect();
        demo.stop();
        keyTimers.forEach(clearTimeout);
      };
    }
    return () => demo.stop();
  }, []);

  const replay = () => {
    const demo = demoRef.current;
    if (!demo) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) demo.showFinal();
    else demo.replay();
  };

  return (
    <figure className="stage m-0" data-demo-phase={phase}>
      <div className="screen">
        <div className="menubar" aria-hidden="true">
          <div className="mb-left">
            <span className="font-bold">Mail</span>
            {["File", "Edit", "View", "Mailbox", "Message", "Format", "Window", "Help"].map((m) => (
              <span key={m} className="max-md:hidden">
                {m}
              </span>
            ))}
          </div>
          <div className="mb-right">
            <span className="mb-sayso" data-glyph={GLYPH[phase]}>
              <span className="mb-glyph" />
            </span>
            <svg className="mb-ico max-md:hidden" viewBox="0 0 18 14">
              <path d="M9 12.6l2-2.1a2.8 2.8 0 0 0-4 0zM4.6 8.1l1.3 1.3a4.4 4.4 0 0 1 6.2 0l1.3-1.3a6.2 6.2 0 0 0-8.8 0zM1.8 5.3l1.3 1.3a8.4 8.4 0 0 1 11.8 0l1.3-1.3a10.2 10.2 0 0 0-14.4 0z" />
            </svg>
            <svg className="mb-ico h-3" viewBox="0 0 26 13">
              <rect x=".75" y=".75" width="21.5" height="11.5" rx="3.2" fill="none" stroke="currentColor" strokeWidth="1.1" opacity=".55" />
              <rect x="2.6" y="2.6" width="15.2" height="7.8" rx="1.6" />
              <path d="M23.7 4.4v4.2a2 2 0 0 0 0-4.2z" opacity=".55" />
            </svg>
            <span>
              <span className="max-md:hidden">Wed 9 Dec&nbsp;&nbsp;</span>9:41
            </span>
          </div>
        </div>

        <div className="desk">
          <div className="win win-notes" aria-hidden="true">
            <div className="win-bar">
              <span className="lights">
                <i />
                <i />
                <i />
              </span>
              <span className="win-title">Notes</span>
            </div>
            <div className="notes-body">
              <div className="notes-list">
                <div className="note is-sel">
                  <b>Thursday prep</b>
                  <span>Pricing slide, second…</span>
                </div>
                <div className="note">
                  <b>Train reading</b>
                  <span>Draft v3, sections 1–2</span>
                </div>
                <div className="note">
                  <b>Weekend</b>
                  <span>Bike brakes, bread</span>
                </div>
              </div>
              <div className="notes-doc">
                <b>Thursday prep</b>
                <span>Pricing slide: tiers or flat?</span>
                <span>Second section reads well</span>
                <span>Ask Amina about the timeline</span>
              </div>
            </div>
          </div>

          <div className="win win-mail">
            <div className="win-bar">
              <span className="lights" aria-hidden="true">
                <i />
                <i />
                <i />
              </span>
              <span className="win-title">Re: Draft for Thursday</span>
              <svg className="send" viewBox="0 0 20 20" aria-hidden="true">
                <path d="M2.5 9.2L17 3l-6.2 14.5-1.9-6.4zM8.9 11.1L17 3" />
              </svg>
            </div>
            <dl className="mail-fields">
              <div>
                <dt>To:</dt>
                <dd>
                  <span className="chip">Amina Okafor</span>
                </dd>
              </div>
              <div>
                <dt>Subject:</dt>
                <dd>Re: Draft for Thursday</dd>
              </div>
            </dl>
            <div className="mail-body">
              <p className="mail-doc">
                <span className="sr-only">Demo email being dictated: {finalText(EMAIL_SCRIPT)}</span>
                <span ref={typedRef} aria-hidden="true" />
                <span className="sd-caret" aria-hidden="true" />
              </p>
            </div>
          </div>
        </div>

        <div className="hud-dock">
          <div ref={hudRef} className="sd-hud" data-phase="idle" aria-hidden="true">
            <span className="sd-hud__bars">
              <i />
              <i />
              <i />
              <i />
              <i />
            </span>
            <span className="sd-hud__spin" />
            <span className="sd-hud__check">✓</span>
            <span className="sd-hud__text">
              <span className="sd-hud__confirmed" />
              <span className="sd-hud__tentative" />
              <span className="sd-hud__hint">Listening…  double-tap ⌘ to finish, Esc to cancel</span>
              <span className="sd-hud__msg" />
            </span>
            <span className="sd-hud__time">0:00</span>
          </div>
        </div>
      </div>

      <figcaption className="stage-foot">
        <div className="keys" aria-hidden="true">
          <span className={`key key-cmd${down === "left" ? " is-down" : ""}`}>
            <span className="key-sym">⌘</span>
            <span className="key-name">command</span>
          </span>
          <span className="key key-space" />
          <span className={`key key-cmd${down === "right" ? " is-down" : ""}`}>
            <span className="key-sym">⌘</span>
            <span className="key-name">command</span>
          </span>
        </div>
        <p className="keys-say">
          Either ⌘, tapped twice, starts and stops. <kbd>Esc</kbd> cancels.
        </p>
        <dl className="readout" aria-hidden="true">
          <div>
            <dt>Menu bar</dt>
            <dd className="readout-phase">{LABEL[phase]}</dd>
          </div>
          <div>
            <dt>Typed</dt>
            <dd>{typedWords} words</dd>
          </div>
          <div>
            <dt>Uploaded</dt>
            <dd>0 bytes</dd>
          </div>
        </dl>
        <button className="replay" type="button" onClick={replay}>
          <ReplayIcon />
          Replay
        </button>
      </figcaption>
    </figure>
  );
}
