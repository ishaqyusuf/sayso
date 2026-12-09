import { REPO_URL } from "@/lib/repo";
import { formatCount } from "@/hooks/use-repo-stats";

import { StarIcon } from "./icons";

const LINKS = [
  ["#how", "How it works"],
  ["#privacy", "Privacy"],
  ["#features", "Features"],
  ["#install", "Install"],
  ["#faq", "FAQ"],
] as const;

export function SiteNav({ stars }: { stars: number }) {
  return (
    <header className="sticky top-0 z-20 border-b border-line bg-bg/80 backdrop-blur-md backdrop-saturate-150">
      <div className="wrap flex h-14 items-center gap-4 md:h-15 md:gap-8">
        <a href="#top" className="brand" aria-label="Sayso, back to top">
          <img src="/favicon.svg" alt="" width={28} height={28} />
          <span>Sayso</span>
        </a>
        <nav aria-label="Sections" className="ml-auto hidden lg:block">
          <ul className="flex gap-6.5 text-[14.5px] text-fg-2">
            {LINKS.map(([href, label]) => (
              <li key={href}>
                <a href={href} className="no-underline transition-colors hover:text-fg">
                  {label}
                </a>
              </li>
            ))}
          </ul>
        </nav>
        <a
          href={REPO_URL}
          className="ml-auto inline-flex h-8.5 items-center gap-2 rounded-[9px] border border-line-2 pr-1.5 pl-3 text-sm font-medium no-underline transition-colors hover:border-fg/30 hover:bg-white/5 lg:ml-0"
        >
          <StarIcon />
          <span>Star</span>
          <span className="min-w-6 rounded-md bg-white/8 px-1.75 py-0.5 text-center font-mono text-[12.5px] tabular-nums">
            {formatCount(stars)}
            <span className="sr-only"> stars on GitHub</span>
          </span>
        </a>
      </div>
    </header>
  );
}
