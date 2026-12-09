import { ROADMAP } from "@/lib/site";

import { Lead, Section, SectionTitle } from "./section";

export function Roadmap() {
  return (
    <Section id="roadmap">
      <div className="wrap split">
        <div className="grid gap-4.5">
          <SectionTitle id="roadmap">What’s&nbsp;next.</SectionTitle>
          <Lead>No dates yet. Star the repo and you’ll see each of these land.</Lead>
        </div>
        <ol className="grid">
          {ROADMAP.map((r) => (
            <li key={r.title} className="grid gap-2 border-t border-line py-5.5 last:border-b md:grid-cols-[140px_1fr] md:gap-5">
              <span className={`inline-flex h-6.5 items-center gap-2.25 font-mono text-[13px] ${r.done ? "text-fg" : "text-fg-2"}`}>
                <i
                  aria-hidden="true"
                  className={`size-2.25 rounded-full ${r.done ? "bg-coral" : "shadow-[inset_0_0_0_1.5px_#6b6f7e]"}`}
                />
                {r.done ? "Available" : "Coming"}
              </span>
              <div>
                <h3 className="text-lg font-medium tracking-[-0.01em]">{r.title}</h3>
                <p className="mt-1 text-[15.5px] text-fg-2">{r.text}</p>
              </div>
            </li>
          ))}
        </ol>
      </div>
    </Section>
  );
}
