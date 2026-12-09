import { useState } from "react";
import { createFileRoute } from "@tanstack/react-router";

import { Compare } from "@/components/landing/compare";
import { Faq } from "@/components/landing/faq";
import { Features } from "@/components/landing/features";
import { Hero } from "@/components/landing/hero";
import { HowItWorks } from "@/components/landing/how-it-works";
import { Install } from "@/components/landing/install";
import { Privacy } from "@/components/landing/privacy";
import { RepoCard } from "@/components/landing/repo-card";
import { Roadmap } from "@/components/landing/roadmap";
import { SiteFooter } from "@/components/landing/site-footer";
import { SiteNav } from "@/components/landing/site-nav";
import { Specs } from "@/components/landing/specs";
import { useRepoStats } from "@/hooks/use-repo-stats";
import type { DemoPhase } from "@/lib/dictation-demo";

export const Route = createFileRoute("/")({ component: Landing });

function Landing() {
  const repo = useRepoStats();
  const [phase, setPhase] = useState<DemoPhase>("idle");

  return (
    <>
      <a className="skip" href="#main">
        Skip to content
      </a>
      <SiteNav stars={repo.stars} />
      <main id="main">
        <Hero stars={repo.stars} onPhase={setPhase} />
        <Specs />
        <HowItWorks phase={phase} />
        <Privacy />
        <Features />
        <Compare />
        <RepoCard repo={repo} />
        <Install />
        <Roadmap />
        <Faq />
      </main>
      <SiteFooter />
    </>
  );
}
