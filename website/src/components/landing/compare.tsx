import { COMPARISON } from "@/lib/site";

import { Lead, Section, SectionTitle } from "./section";

export function Compare() {
  return (
    <Section id="compare">
      <div className="wrap">
        <div className="mb-9 grid items-end gap-x-14 gap-y-5 md:mb-12 lg:grid-cols-[minmax(0,7fr)_minmax(0,5fr)]">
          <SectionTitle id="compare">Sayso next to typical cloud&nbsp;dictation.</SectionTitle>
          <Lead>Cloud services differ, so the right-hand column says “usually” where it varies. Check the one you use.</Lead>
        </div>
        <div className="table-scroll" tabIndex={0} role="region" aria-label="Comparison table">
          <table className="cmp">
            <thead>
              <tr>
                <th scope="col">
                  <span className="sr-only">Question</span>
                </th>
                <th scope="col" className="col-sayso">
                  Sayso
                </th>
                <th scope="col">Typical cloud dictation</th>
              </tr>
            </thead>
            <tbody>
              {COMPARISON.map(([q, sayso, cloud]) => (
                <tr key={q}>
                  <th scope="row">{q}</th>
                  <td className="col-sayso" data-label="Sayso">
                    {sayso}
                  </td>
                  <td data-label="Typical cloud">{cloud}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </Section>
  );
}
