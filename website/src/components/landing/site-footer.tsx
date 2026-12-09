import { REPO_URL } from "@/lib/repo";

export function SiteFooter() {
  return (
    <footer className="mt-(--sec-y) border-t border-line pt-9 pb-11">
      <div className="wrap flex flex-wrap items-center gap-7">
        <a href="#top" className="brand" aria-label="Sayso, back to top">
          <img src="/favicon.svg" alt="" width={24} height={24} />
          <span>Sayso</span>
        </a>
        <p className="text-[14.5px] text-fg-3">Free and open source under the MIT licence. Made on a Mac, for Macs.</p>
        <ul className="flex gap-5.5 text-[14.5px] text-fg-2 md:ml-auto">
          <li>
            <a className="no-underline hover:text-fg hover:underline" href={REPO_URL}>
              GitHub
            </a>
          </li>
          <li>
            <a className="no-underline hover:text-fg hover:underline" href={`${REPO_URL}/blob/main/LICENSE`}>
              MIT licence
            </a>
          </li>
          <li>
            <a className="no-underline hover:text-fg hover:underline" href="#install">
              Build from source
            </a>
          </li>
        </ul>
      </div>
    </footer>
  );
}
