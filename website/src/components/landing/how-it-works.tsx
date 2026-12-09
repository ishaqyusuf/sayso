import type { DemoPhase } from "@/lib/dictation-demo";

import { Lead, Section, SectionTitle } from "./section";

const STEPS = [
  {
    key: "idle",
    glyph: "idle",
    title: "Idle",
    text: "Put the cursor anywhere you can type: Mail, Slack, VS Code, a browser. Double-tap ⌘ to start. Either key works, or set it to only the left or only the right one.",
  },
  {
    key: "listening",
    glyph: "listening",
    title: "Listening",
    text: "Talk normally. New words show up in the HUD first, while Whisper may still change them. Once it settles on a word, Sayso types it at your cursor, and typed words are never taken back.",
  },
  {
    key: "finishing",
    glyph: "processing",
    title: "Finishing",
    text: "Double-tap ⌘ again. Sayso transcribes your last few words, types them and goes back to idle. Press Esc at any point to cancel.",
  },
] as const;

const LIVE: Record<DemoPhase, string> = { idle: "idle", listening: "listening", finishing: "finishing", done: "idle" };

export function HowItWorks({ phase }: { phase: DemoPhase }) {
  return (
    <Section id="how">
      <div className="wrap">
        <div className="mb-9 grid items-end gap-x-14 gap-y-5 md:mb-12 lg:grid-cols-[minmax(0,7fr)_minmax(0,5fr)]">
          <SectionTitle id="how">Three states, all in the menu&nbsp;bar.</SectionTitle>
          <Lead>Sayso has no Dock icon and no window to manage. A small glyph next to the clock tells you what it’s doing.</Lead>
        </div>
        <ol className="grid gap-9 md:grid-cols-3 md:gap-6">
          {STEPS.map((s) => (
            <li key={s.key} className={`step grid content-start gap-3.5${LIVE[phase] === s.key ? " is-live" : ""}`}>
              <div className="step-bar" aria-hidden="true">
                <span className={`step-glyph g-${s.glyph}`} />
                <span className="text-[#b9bcc7]">9:41</span>
              </div>
              <h3 className="text-xl font-semibold tracking-[-0.015em]">{s.title}</h3>
              <p className="text-[15.5px] leading-[1.6] text-fg-2">{s.text}</p>
            </li>
          ))}
        </ol>
        <p className="mt-10 border-t border-line pt-5 text-[15px] text-fg-2">
          Prefer a single insert? Turn off <q className="text-fg">Type words live while I speak</q> and Sayso pastes the whole
          transcript when you finish.
        </p>
      </div>
    </Section>
  );
}
