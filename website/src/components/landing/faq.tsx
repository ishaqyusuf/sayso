import { FAQ } from "@/lib/site";

import { Section, SectionTitle } from "./section";

export function Faq() {
  return (
    <Section id="faq">
      <div className="wrap split">
        <div>
          <SectionTitle id="faq">Questions.</SectionTitle>
        </div>
        <div className="faq-list">
          {FAQ.map(([q, a]) => (
            <details key={q}>
              <summary>{q}</summary>
              <p>{a}</p>
            </details>
          ))}
        </div>
      </div>
    </Section>
  );
}
