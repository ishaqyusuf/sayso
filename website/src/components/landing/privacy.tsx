import { Lead, Section, SectionTitle } from "./section";

const DOWNLOADS = [
  ["Whisper large-v3-turbo (q5_0)", "574 MB"],
  ["Whisper base", "148 MB"],
  ["Silero VAD", "1 MB"],
] as const;

export function Privacy() {
  return (
    <Section id="privacy">
      <div className="wrap split">
        <div className="grid gap-4.5">
          <SectionTitle id="privacy">Your voice stays on this&nbsp;Mac.</SectionTitle>
          <Lead>
            Sayso records, transcribes and types on your machine. It has no account and no analytics, and dictation works with
            Wi-Fi switched off.
          </Lead>
          <Lead>
            Transcripts stay on your Mac too, in the History window, where you can copy or delete them. The code is MIT-licensed
            on GitHub, so you can check every line that touches the microphone.
          </Lead>
        </div>
        <div className="ledger">
          <table>
            <caption>Every network request Sayso makes</caption>
            <thead className="sr-only">
              <tr>
                <th scope="col">When</th>
                <th scope="col">What</th>
                <th scope="col">Size</th>
              </tr>
            </thead>
            <tbody>
              <tr className="grp">
                <th scope="rowgroup" colSpan={3}>
                  First launch, once <span className="host">huggingface.co</span>
                </th>
              </tr>
              {DOWNLOADS.map(([what, size]) => (
                <tr key={what}>
                  <td />
                  <td>{what}</td>
                  <td className="r">{size}</td>
                </tr>
              ))}
              <tr className="grp">
                <th scope="rowgroup" colSpan={3}>
                  While you dictate
                </th>
              </tr>
              <tr className="live">
                <td />
                <td>Nothing</td>
                <td className="r">0 bytes</td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </Section>
  );
}
