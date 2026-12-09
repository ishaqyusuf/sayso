import type { SVGProps } from "react";

type P = SVGProps<SVGSVGElement>;

export function StarIcon(props: P) {
  return (
    <svg viewBox="0 0 16 16" aria-hidden="true" className="size-4 flex-none fill-current" {...props}>
      <path d="M8 1.6l1.95 3.95 4.36.63-3.15 3.08.74 4.34L8 11.55l-3.9 2.05.74-4.34L1.7 6.18l4.36-.63z" />
    </svg>
  );
}

export function ReplayIcon(props: P) {
  return (
    <svg viewBox="0 0 16 16" aria-hidden="true" className="size-4 flex-none" {...props}>
      <path d="M3.2 8a4.8 4.8 0 1 0 1.5-3.5M3 2.2v2.6h2.6" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

export function CopyIcon(props: P) {
  return (
    <svg viewBox="0 0 16 16" aria-hidden="true" className="size-4 flex-none" {...props}>
      <rect x="5" y="5" width="8.5" height="8.5" rx="1.6" fill="none" stroke="currentColor" strokeWidth="1.4" />
      <path d="M10.5 3.2V3a1.5 1.5 0 0 0-1.5-1.5H3.5A1.5 1.5 0 0 0 2 3v5.5A1.5 1.5 0 0 0 3.5 10h.3" fill="none" stroke="currentColor" strokeWidth="1.4" />
    </svg>
  );
}

export function GitHubIcon(props: P) {
  return (
    <svg viewBox="0 0 16 16" aria-hidden="true" className="size-4 flex-none fill-current" {...props}>
      <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.013 8.013 0 0016 8c0-4.42-3.58-8-8-8z" />
    </svg>
  );
}
