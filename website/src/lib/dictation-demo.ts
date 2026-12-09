/**
 * Scripted Sayso dictation, mirroring the real app:
 * - double-tap ⌘ starts listening; the HUD shows five coral level bars and a timer;
 * - words are first heard as *tentative* (HUD only, may still change);
 * - once agreed they are *confirmed* and typed at the caret, ~3 words (≈1.5 s) behind speech;
 * - typed words are never taken back; double-tap ⌘ again finishes.
 *
 * It writes straight into DOM nodes (text + transforms) so the page never re-renders per frame.
 * Ported from the Workshop kit (`workshop/work/sayso/website/landing/_shared/sayso-demo.js`).
 */

export type DemoPhase = "idle" | "listening" | "finishing" | "done";

export type DemoElements = {
  typed: HTMLElement;
  hud: HTMLElement;
  hudConfirmed: HTMLElement;
  hudTentative: HTMLElement;
  hudMessage: HTMLElement;
  hudTime: HTMLElement;
  bars: HTMLElement[];
};

export type DemoCallbacks = {
  onPhase?: (phase: DemoPhase) => void;
  onTrigger?: (kind: "start" | "stop") => void;
  onTypedWords?: (count: number) => void;
};

type Token = { final: string; first?: string };
type Heard = { text: string; confirmed: boolean };

/** "word {final|heardFirst} word": braces mark a word Whisper first hears wrong, then revises. */
export const EMAIL_SCRIPT =
  "Hi Amina, thanks for sending the draft over. I read it on the train this morning and the second section is ready {to|two} go. Can we talk through the pricing slide on Thursday?";

export function tokenize(text: string): Token[] {
  const out: Token[] = [];
  const re = /\{([^|}]+)\|([^}]+)\}|(\S+)/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text))) {
    if (m[3]) out.push({ final: m[3] });
    else out.push({ final: m[1]!, first: m[2]! });
  }
  return out;
}

export function finalText(text: string): string {
  return tokenize(text)
    .map((t) => t.final)
    .join(" ");
}

const LAG = 3; // a word is confirmed once ~3 newer words agree (≈1.2–1.5 s behind speech)
const WEIGHTS = [0.5, 0.8, 1, 0.8, 0.5]; // HUD.swift LevelBars

export class DictationDemo {
  private tokens: Token[];
  private timers: ReturnType<typeof setTimeout>[] = [];
  private raf = 0;
  private clock: ReturnType<typeof setInterval> | undefined;
  private heard: Heard[] = [];
  private confirmedCount = 0;
  private typedText = "";
  private shown = 0;
  private typing = false;
  private speaking = false;
  private level = 0;
  private phase: DemoPhase = "idle";
  private running = false;

  constructor(
    private el: DemoElements,
    script: string,
    private cb: DemoCallbacks = {},
    private loop = true,
  ) {
    this.tokens = tokenize(script);
  }

  private at(ms: number, fn: () => void) {
    this.timers.push(setTimeout(fn, ms));
  }

  private clear() {
    this.timers.forEach(clearTimeout);
    this.timers = [];
    cancelAnimationFrame(this.raf);
    clearInterval(this.clock);
  }

  private setPhase(phase: DemoPhase, message?: string) {
    this.phase = phase;
    this.el.hud.dataset.phase = phase;
    if (message !== undefined) this.el.hudMessage.textContent = message;
    this.cb.onPhase?.(phase);
  }

  private reset() {
    this.clear();
    this.heard = [];
    this.confirmedCount = 0;
    this.typedText = "";
    this.shown = 0;
    this.typing = false;
    this.speaking = false;
    this.level = 0;
    this.el.typed.textContent = "";
    this.el.hudConfirmed.textContent = "";
    this.el.hudTentative.textContent = "";
    this.el.hudTime.textContent = "0:00";
    this.el.bars.forEach((b) => (b.style.transform = "scaleY(0.18)"));
    this.el.hud.classList.remove("has-words");
    this.cb.onTypedWords?.(0);
    this.setPhase("idle", "");
  }

  private renderHud() {
    const confirmed = this.heard
      .filter((w) => w.confirmed)
      .map((w) => w.text)
      .join(" ");
    const tentative = this.heard
      .filter((w) => !w.confirmed)
      .map((w) => w.text)
      .join(" ");
    const tail = confirmed.length > 44 ? "…" + confirmed.slice(-44) : confirmed;
    this.el.hudConfirmed.textContent = tail;
    this.el.hudTentative.textContent = tentative ? (tail ? " " : "") + tentative : "";
    this.el.hud.classList.toggle("has-words", Boolean(confirmed || tentative));
  }

  /** Synthetic keystrokes: a few ms per character, like the app's CGEvent typing. */
  private typeConfirmed(word: string) {
    this.typedText += (this.typedText ? " " : "") + word;
    if (this.typing) return;
    this.typing = true;
    const step = () => {
      if (this.shown < this.typedText.length) {
        this.shown++;
        this.el.typed.textContent = this.typedText.slice(0, this.shown);
        this.at(14, step);
      } else this.typing = false;
    };
    step();
  }

  private confirmUpTo(n: number) {
    while (this.confirmedCount < n && this.confirmedCount < this.heard.length) {
      const w = this.heard[this.confirmedCount]!;
      w.confirmed = true;
      this.typeConfirmed(w.text);
      this.confirmedCount++;
    }
    this.cb.onTypedWords?.(this.confirmedCount);
    this.renderHud();
  }

  private animateBars(start: number) {
    const tick = (now: number) => {
      const t = (now - start) / 1000;
      const speaking = this.phase === "listening" && this.speaking;
      const target = speaking ? 0.45 + 0.5 * Math.abs(Math.sin(t * 7.3) * Math.cos(t * 3.1)) : 0.06;
      this.level += (target - this.level) * 0.35;
      this.el.bars.forEach((b, i) => {
        const jitter = speaking ? 0.85 + 0.3 * Math.abs(Math.sin(t * (5 + i * 1.7))) : 1;
        const v = Math.min(1, this.level * WEIGHTS[i]! * jitter);
        b.style.transform = `scaleY(${(0.18 + 0.82 * v).toFixed(3)})`;
      });
      if (this.phase === "listening") this.raf = requestAnimationFrame(tick);
    };
    this.raf = requestAnimationFrame(tick);
  }

  play() {
    if (this.running) return;
    this.running = true;
    this.reset();
    let t = 900;
    this.at(t, () => this.cb.onTrigger?.("start"));
    t += 380;
    this.at(t, () => {
      this.setPhase("listening");
      const started = performance.now();
      this.clock = setInterval(() => {
        const s = Math.floor((performance.now() - started) / 1000);
        this.el.hudTime.textContent = `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
      }, 250);
      this.animateBars(started);
    });
    t += 650;
    this.at(t, () => (this.speaking = true));
    this.tokens.forEach((tok, idx) => {
      const dur = 230 + Math.min(260, tok.final.length * 34) + (/[,.?!:]$/.test(tok.final) ? 260 : 0);
      this.at(t, () => {
        this.heard.push({ text: tok.first ?? tok.final, confirmed: false });
        this.renderHud();
      });
      if (tok.first) {
        this.at(t + 520, () => {
          const w = this.heard[idx];
          if (w && !w.confirmed) {
            w.text = tok.final; // tentative revision, before it is ever typed
            this.renderHud();
          }
        });
      }
      this.at(t + 60, () => this.confirmUpTo(idx + 1 - LAG));
      t += dur;
    });
    this.at(t, () => (this.speaking = false));
    t += 700;
    this.at(t, () => this.cb.onTrigger?.("stop"));
    t += 300;
    this.at(t, () => {
      clearInterval(this.clock);
      this.setPhase("finishing", "Finishing…");
    });
    t += 520;
    this.at(t, () => this.confirmUpTo(this.tokens.length));
    t += 380;
    this.at(t, () => this.setPhase("done", `Typed ${this.tokens.length} words`));
    t += 1500;
    this.at(t, () => this.setPhase("idle", ""));
    t += 3200;
    this.at(t, () => {
      this.running = false;
      if (this.loop) this.play();
    });
  }

  stop() {
    this.clear();
    this.running = false;
  }

  replay() {
    this.stop();
    this.play();
  }

  /** Reduced motion: the finished state, held still. */
  showFinal() {
    this.reset();
    this.heard = this.tokens.map((t) => ({ text: t.final, confirmed: true }));
    this.typedText = this.heard.map((w) => w.text).join(" ");
    this.shown = this.typedText.length;
    this.el.typed.textContent = this.typedText;
    this.confirmedCount = this.heard.length;
    this.cb.onTypedWords?.(this.confirmedCount);
    this.renderHud();
    this.setPhase("listening");
    const still = [0.45, 0.75, 1, 0.7, 0.4];
    this.el.bars.forEach((b, i) => (b.style.transform = `scaleY(${still[i]})`));
  }
}
