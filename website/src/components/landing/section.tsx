import type { ReactNode } from "react";

/** Section shell: consistent vertical rhythm and an id/heading pair for the nav. */
export function Section({ id, className = "", children }: { id: string; className?: string; children: ReactNode }) {
  return (
    <section id={id} aria-labelledby={`${id}-title`} className={`pt-(--sec-y) ${className}`}>
      {children}
    </section>
  );
}

export function SectionTitle({ id, children }: { id: string; children: ReactNode }) {
  return (
    <h2 id={`${id}-title`} className="text-[clamp(32px,3.4vw,48px)] leading-[1.05] font-semibold tracking-[-0.03em] text-balance">
      {children}
    </h2>
  );
}

export function Lead({ children }: { children: ReactNode }) {
  return <p className="max-w-[32em] text-fg-2 text-pretty">{children}</p>;
}
