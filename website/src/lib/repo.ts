export type RepoSnapshot = {
  stars: number;
  forks: number;
  pushedAt: string;
  license: string;
  /** When the build fetched it; null means the build used the fallback values. */
  fetchedAt: string | null;
};

declare const __REPO_SNAPSHOT__: RepoSnapshot;

export const REPO_URL = "https://github.com/ishaqyusuf/sayso";
export const REPO_API = "https://api.github.com/repos/ishaqyusuf/sayso";
export const BUILD_SNAPSHOT: RepoSnapshot = __REPO_SNAPSHOT__;
