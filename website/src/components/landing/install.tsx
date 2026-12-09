import { useRef, useState } from "react";

import { INSTALL_COMMANDS } from "@/lib/site";

import { CopyIcon } from "./icons";
import { Lead, Section, SectionTitle } from "./section";

const REQS = [
  ["macOS", "14 Sonoma or later"],
  ["Chip", "Apple Silicon"],
  ["Tools", "Xcode and Homebrew"],
  ["Disk", "about 720 MB of models"],
] as const;

const COPY_TEXT = INSTALL_COMMANDS.map((c) => c.cmd).join("\n");

export function Install() {
  const [state, setState] = useState<"idle" | "copied" | "failed">("idle");
  const timer = useRef<ReturnType<typeof setTimeout>>(undefined);

  const done = (ok: boolean) => {
    setState(ok ? "copied" : "failed");
    clearTimeout(timer.current);
    timer.current = setTimeout(() => setState("idle"), 2200);
  };

  const copy = () => {
    const fallback = () => {
      const ta = document.createElement("textarea");
      ta.value = COPY_TEXT;
      ta.setAttribute("readonly", "");
      ta.style.position = "fixed";
      ta.style.opacity = "0";
      document.body.appendChild(ta);
      ta.select();
      let ok = false;
      try {
        ok = document.execCommand("copy");
      } catch {
        ok = false;
      }
      ta.remove();
      done(ok);
    };
    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(COPY_TEXT).then(() => done(true), fallback);
    } else fallback();
  };

  return (
    <Section id="install">
      <div className="wrap split lg:grid-cols-[minmax(0,4fr)_minmax(0,8fr)]">
        <div className="grid gap-4.5">
          <SectionTitle id="install">Build it from&nbsp;source.</SectionTitle>
          <Lead>
            Until the signed download is ready, you build Sayso yourself. It takes four commands. The slowest step is
            downloading about 720&nbsp;MB of models.
          </Lead>
          <ul className="mt-2.5 text-[15px]">
            {REQS.map(([k, v]) => (
              <li key={k} className="grid grid-cols-[76px_1fr] border-t border-line py-2.75 last:border-b">
                <span className="font-mono text-[13px] leading-[1.9] text-fg-3">{k}</span>
                {v}
              </li>
            ))}
          </ul>
        </div>
        <div className="min-w-0">
          <div className="term" role="group" aria-label="Install commands">
            <div className="term-bar">
              <span className="lights" aria-hidden="true">
                <i />
                <i />
                <i />
              </span>
              <span className="term-title">zsh</span>
              <button className={`copy${state === "copied" ? " is-copied" : ""}`} type="button" onClick={copy}>
                <CopyIcon />
                <span>{state === "copied" ? "Copied" : state === "failed" ? "Select and copy" : "Copy"}</span>
              </button>
            </div>
            <pre className="term-body" tabIndex={0} aria-label="Install commands">
              <code>
                {INSTALL_COMMANDS.map((c, i) => (
                  <span key={c.cmd} className="ln">
                    <span className="pr" aria-hidden="true">
                      $
                    </span>{" "}
                    {c.cmd}
                    {"note" in c ? (
                      <>
                        {" ".repeat(Math.max(1, 23 - c.cmd.length))}
                        <span className="cm">{c.note}</span>
                      </>
                    ) : null}
                    {i < INSTALL_COMMANDS.length - 1 ? "\n" : ""}
                  </span>
                ))}
              </code>
            </pre>
            <p className="sr-only" aria-live="polite">
              {state === "copied" ? "Install commands copied to the clipboard." : state === "failed" ? "Copy failed. Select the commands and copy them." : ""}
            </p>
          </div>
          <p className="mt-4.5 max-w-[40em] text-[15px] text-fg-2">
            On first launch, macOS asks for <b className="font-medium text-fg">Microphone</b> and{" "}
            <b className="font-medium text-fg">Accessibility</b>. Accessibility is what lets Sayso hear the ⌘⌘ shortcut in other
            apps and type into them.
          </p>
        </div>
      </div>
    </Section>
  );
}
