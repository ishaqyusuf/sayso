import { SPECS } from "@/lib/site";

export function Specs() {
  return (
    <section className="mt-18 border-y border-line md:mt-[clamp(72px,8vw,120px)]" aria-labelledby="specs-title">
      <h2 id="specs-title" className="sr-only">
        Measured numbers
      </h2>
      <div className="wrap">
        <dl className="spec-row">
          {SPECS.map((s) => (
            <div key={s.unit + s.num} className="spec">
              <dt className="flex items-baseline gap-2">
                <span className="font-mono text-[clamp(40px,4vw,56px)] leading-none tracking-[-0.04em] tabular-nums">{s.num}</span>
                <span className="font-mono text-[15px] text-fg-2">{s.unit}</span>
              </dt>
              <dd className="max-w-[23em] text-[13.5px] leading-normal text-fg-2 md:text-[14.5px]">{s.text}</dd>
            </div>
          ))}
        </dl>
      </div>
    </section>
  );
}
