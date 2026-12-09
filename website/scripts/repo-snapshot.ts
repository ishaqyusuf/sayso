// Build-time GitHub snapshot for the landing page. Runs inside vite.config.ts, so the prerendered
// HTML ships real numbers. The browser refreshes them later; if GitHub is unreachable or rate-limits
// the build, we fall back to the last known values instead of failing the deploy.
import type { RepoSnapshot } from "../src/lib/repo";

const FALLBACK: RepoSnapshot = {
  stars: 0,
  forks: 0,
  pushedAt: "2026-12-09T07:33:25Z",
  license: "MIT",
  fetchedAt: null,
};

export async function getRepoSnapshot(): Promise<RepoSnapshot> {
  try {
    const headers: Record<string, string> = {
      Accept: "application/vnd.github+json",
      "User-Agent": "sayso-website-build",
    };
    if (process.env.GITHUB_TOKEN) headers.Authorization = `Bearer ${process.env.GITHUB_TOKEN}`;
    const res = await fetch("https://api.github.com/repos/ishaqyusuf/sayso", {
      headers,
      signal: AbortSignal.timeout(8000),
    });
    if (!res.ok) throw new Error(`GitHub API ${res.status}`);
    const d = (await res.json()) as {
      stargazers_count?: number;
      forks_count?: number;
      pushed_at?: string;
      license?: { spdx_id?: string } | null;
    };
    return {
      stars: d.stargazers_count ?? FALLBACK.stars,
      forks: d.forks_count ?? FALLBACK.forks,
      pushedAt: d.pushed_at ?? FALLBACK.pushedAt,
      license: d.license?.spdx_id ?? FALLBACK.license,
      fetchedAt: new Date().toISOString(),
    };
  } catch (err) {
    console.warn(`[repo-snapshot] using fallback: ${(err as Error).message}`);
    return FALLBACK;
  }
}
