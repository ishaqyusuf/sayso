import { FEATURES } from "@/lib/site";

import { Lead, Section, SectionTitle } from "./section";

export function Features() {
  return (
    <Section id="features">
      <div className="wrap split lg:grid-cols-[minmax(0,4fr)_minmax(0,8fr)]">
        <div className="grid gap-4.5 lg:sticky lg:top-25">
          <SectionTitle id="features">What’s in the&nbsp;app.</SectionTitle>
          <Lead>One shortcut, one floating capsule and a settings window you’ll open about twice.</Lead>
          <div className="mini-hud" aria-hidden="true">
            <span className="mh-bars">
              <i />
              <i />
              <i />
              <i />
              <i />
            </span>
            <span className="min-w-0 flex-1 truncate">
              <span className="text-(--sd-hud-dim)">second section is ready to</span> go
            </span>
            <span className="font-mono text-xs text-(--sd-hud-dim)">0:07</span>
          </div>
        </div>
        <dl className="grid gap-x-10 md:grid-cols-2">
          {FEATURES.map(([title, text]) => (
            <div key={title} className="grid content-start gap-2 border-t border-line pt-5.5 pb-6.5">
              <dt className="text-[17px] font-medium tracking-[-0.01em]">{title}</dt>
              <dd className="text-[15.5px] leading-[1.6] text-fg-2">{text}</dd>
            </div>
          ))}
        </dl>
      </div>
    </Section>
  );
}
