import { formatCount, formatDate } from "@/hooks/use-repo-stats";
import { REPO_URL, type RepoSnapshot } from "@/lib/repo";

import { StarIcon } from "./icons";
import { Lead, Section, SectionTitle } from "./section";

export function RepoCard({ repo }: { repo: RepoSnapshot }) {
  return (
    <Section id="github">
      <div className="wrap grid items-center gap-x-18 gap-y-10 lg:grid-cols-[minmax(0,5fr)_minmax(0,7fr)]">
        <div className="grid gap-4.5">
          <SectionTitle id="github">The whole app is on&nbsp;GitHub.</SectionTitle>
          <Lead>Sayso is MIT-licensed. Star the repo to follow releases, including the signed download when it ships.</Lead>
        </div>
        <div className="grid justify-items-start gap-7 rounded-2xl bg-raise px-5.5 py-6 shadow-[inset_0_0_0_1px_var(--color-line)] md:px-8 md:pt-7.5 md:pb-8">
          <a className="font-mono text-base text-fg-2 no-underline hover:text-fg" href={REPO_URL}>
            ishaqyusuf/<b className="font-medium text-fg">sayso</b>
          </a>
          <dl className="grid w-full grid-cols-2 items-end gap-5 gap-y-5.5 md:grid-cols-[1.4fr_1fr_1fr_1.4fr]">
            <div className="col-span-2 grid gap-1.5 md:col-span-1">
              <dt className="text-[13px] text-fg-3">Stars</dt>
              <dd className="font-mono text-[clamp(48px,5vw,72px)] leading-[0.9] tracking-[-0.04em] tabular-nums">
                {formatCount(repo.stars)}
              </dd>
            </div>
            <Stat label="Forks" value={formatCount(repo.forks)} />
            <Stat label="License" value={repo.license} />
            <Stat label="Last push" value={formatDate(repo.pushedAt)} />
          </dl>
          <a className="btn btn-primary max-md:w-full" href={REPO_URL}>
            <StarIcon />
            Star on GitHub
          </a>
        </div>
      </div>
    </Section>
  );
}

function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div className="grid gap-1.5">
      <dt className="text-[13px] text-fg-3">{label}</dt>
      <dd className="font-mono text-[22px] leading-[1.1] whitespace-nowrap tabular-nums">{value}</dd>
    </div>
  );
}
