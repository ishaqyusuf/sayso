import { useEffect, useState } from "react";

import { BUILD_SNAPSHOT, REPO_API, type RepoSnapshot } from "@/lib/repo";

const CACHE_KEY = "sayso:repo-stats";
const CACHE_MS = 10 * 60 * 1000; // stay well inside GitHub's 60 unauthenticated requests / hour

/**
 * Starts from the numbers baked in at build time (so the prerendered HTML is never empty),
 * then refreshes from the GitHub API in the browser. Any failure keeps the build snapshot.
 */
export function useRepoStats(): RepoSnapshot {
  const [stats, setStats] = useState<RepoSnapshot>(BUILD_SNAPSHOT);

  useEffect(() => {
    let cancelled = false;
    try {
      const cached = JSON.parse(sessionStorage.getItem(CACHE_KEY) ?? "null") as
        | { at: number; data: RepoSnapshot }
        | null;
      if (cached && Date.now() - cached.at < CACHE_MS) {
        setStats(cached.data);
        return;
      }
    } catch {
      // storage unavailable: fall through to a network refresh
    }

    const ctrl = new AbortController();
    fetch(REPO_API, { headers: { Accept: "application/vnd.github+json" }, signal: ctrl.signal })
      .then((res) => (res.ok ? res.json() : Promise.reject(new Error(String(res.status)))))
      .then((d: { stargazers_count?: number; forks_count?: number; pushed_at?: string; license?: { spdx_id?: string } | null }) => {
        if (cancelled || typeof d.stargazers_count !== "number") return;
        const next: RepoSnapshot = {
          stars: d.stargazers_count,
          forks: d.forks_count ?? BUILD_SNAPSHOT.forks,
          pushedAt: d.pushed_at ?? BUILD_SNAPSHOT.pushedAt,
          license: d.license?.spdx_id ?? BUILD_SNAPSHOT.license,
          fetchedAt: new Date().toISOString(),
        };
        setStats(next);
        try {
          sessionStorage.setItem(CACHE_KEY, JSON.stringify({ at: Date.now(), data: next }));
        } catch {
          // ignore
        }
      })
      .catch(() => {
        // rate-limited or offline: keep the build-time snapshot
      });
    return () => {
      cancelled = true;
      ctrl.abort();
    };
  }, []);

  return stats;
}

export function formatCount(n: number): string {
  if (n < 1000) return String(n);
  const k = n / 1000;
  return `${k >= 10 ? Math.round(k) : k.toFixed(1).replace(/\.0$/, "")}k`;
}

export function formatDate(iso: string): string {
  return new Date(iso).toLocaleDateString("en", { month: "short", day: "numeric", year: "numeric", timeZone: "UTC" });
}
