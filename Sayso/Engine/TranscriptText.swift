import Foundation

/// One word of a hypothesis, as the live transcriber tracks it.
struct HypothesisWord: Equatable, Sendable {
    /// The word as Whisper wrote it (with punctuation), no surrounding whitespace.
    let text: String
    /// False for scripts written without spaces (CJK, Thai): the word joins the previous one directly.
    let spaceBefore: Bool
    /// Estimated start/end in seconds, relative to the transcribed buffer (interpolated within the segment).
    let start: TimeInterval
    let end: TimeInterval
    /// Index of the Whisper segment the word came from.
    let segment: Int

    /// Lowercased letters and digits only; used to compare words across passes.
    var key: String { TranscriptText.normalize(text) }
}

enum TranscriptText {
    // MARK: Words

    /// Split segments into words with interpolated times. Segments must already be filtered.
    static func words(from segments: [TranscriptSegment]) -> [HypothesisWord] {
        var result: [HypothesisWord] = []
        for (index, segment) in segments.enumerated() {
            let pieces = splitWords(segment.text)
            guard !pieces.isEmpty else { continue }
            let totalChars = pieces.reduce(0) { $0 + max(1, $1.text.count) }
            let duration = max(0, segment.end - segment.start)
            var cursor = 0
            for piece in pieces {
                let length = max(1, piece.text.count)
                let start = segment.start + duration * Double(cursor) / Double(totalChars)
                cursor += length
                let end = segment.start + duration * Double(cursor) / Double(totalChars)
                result.append(HypothesisWord(text: piece.text, spaceBefore: piece.spaceBefore,
                                             start: start, end: end, segment: index))
            }
        }
        return result
    }

    /// Whitespace split; in scripts written without spaces (CJK, Thai…) each character is its own word.
    /// Punctuation right after such a character stays attached to it.
    static func splitWords(_ text: String) -> [(text: String, spaceBefore: Bool)] {
        var result: [(text: String, spaceBefore: Bool)] = []
        for chunk in text.split(whereSeparator: { $0.isWhitespace }) {
            var tokens: [String] = []
            var current = ""
            var currentIsUnspaced = false
            for character in chunk {
                if isUnspacedScript(character) {
                    if !current.isEmpty { tokens.append(current) }
                    current = String(character)
                    currentIsUnspaced = true
                } else if currentIsUnspaced && !isWordCharacter(character) {
                    current.append(character)           // "字。" stays together
                } else {
                    if currentIsUnspaced { tokens.append(current); current = "" }
                    currentIsUnspaced = false
                    current.append(character)
                }
            }
            if !current.isEmpty { tokens.append(current) }
            for (index, token) in tokens.enumerated() {
                // Closing punctuation on its own (", " at the start of a segment) joins the previous word.
                let closing = token.allSatisfy { ",.;:!?)]}…%»”’".contains($0) }
                result.append((text: token, spaceBefore: index == 0 && !closing))
            }
        }
        return result
    }

    static func isWordCharacter(_ character: Character) -> Bool {
        character.unicodeScalars.contains { CharacterSet.alphanumerics.contains($0) }
    }

    static func isUnspacedScript(_ character: Character) -> Bool {
        guard let scalar = character.unicodeScalars.first else { return false }
        switch scalar.value {
        case 0x3040...0x30FF,   // Hiragana, Katakana
             0x3400...0x4DBF,   // CJK Ext A
             0x4E00...0x9FFF,   // CJK Unified
             0xF900...0xFAFF,   // CJK Compatibility
             0x0E00...0x0E7F,   // Thai
             0x0E80...0x0EFF,   // Lao
             0x1000...0x109F,   // Myanmar
             0x1780...0x17FF,   // Khmer
             0x20000...0x2FFFF: // CJK Ext B+
            return true
        default:
            return false
        }
    }

    static func normalize(_ word: String) -> String {
        let folded = word.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
        let kept = folded.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }
        let key = String(String.UnicodeScalarView(kept))
        return key.isEmpty ? word : key
    }

    /// Join words into text that can be appended after `previous` (empty previous → no leading space).
    static func join(_ words: [HypothesisWord], after previous: String) -> String {
        var output = ""
        var hasText = !previous.isEmpty
        for word in words {
            if hasText && word.spaceBefore { output += " " }
            output += word.text
            hasText = true
        }
        return output
    }

    // MARK: Agreement

    static func endsWithPunctuation(_ word: String) -> Bool {
        guard let last = word.unicodeScalars.last else { return false }
        return CharacterSet.punctuationCharacters.contains(last)
    }

    /// Number of leading words on which both lists agree (normalized comparison).
    static func commonPrefixCount(_ a: [HypothesisWord], _ b: [HypothesisWord]) -> Int {
        var count = 0
        while count < a.count, count < b.count, a[count].key == b[count].key { count += 1 }
        return count
    }

    /// Where the already-confirmed words `confirmed` end inside a new hypothesis `words`.
    ///
    /// Returns the index `j` such that `words[0..<j]` is the best (word-level edit distance) match for
    /// `confirmed`; everything from `j` on is new. Tolerates Whisper re-wording, dropping or adding a
    /// word inside the already-confirmed region.
    static func alignedPrefixLength(confirmed: [HypothesisWord], in words: [HypothesisWord]) -> Int {
        align(confirmed: confirmed, in: words).length
    }

    /// Like `alignedPrefixLength`, also returning the word edit distance of the match (0 = identical).
    static func align(confirmed: [HypothesisWord], in words: [HypothesisWord]) -> (length: Int, distance: Int) {
        let m = confirmed.count
        let n = words.count
        guard m > 0 else { return (0, 0) }
        guard n > 0 else { return (0, m) }
        let a = confirmed.map(\.key)
        let b = words.map(\.key)
        // dp[i][j] = edit distance between a[0..<i] and b[0..<j]
        var previous = Array(0...n)
        var current = Array(repeating: 0, count: n + 1)
        for i in 1...m {
            current[0] = i
            for j in 1...n {
                let cost = a[i - 1] == b[j - 1] ? 0 : 1
                current[j] = min(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost)
            }
            swap(&previous, &current)
        }
        // previous == dp[m][*]. Pick the smallest distance; on ties prefer the j whose last word matches
        // the last confirmed word, then the j closest to m.
        var best = 0
        var bestScore = (Int.max, 1, Int.max)
        for j in 0...n {
            let lastMatches = j > 0 && b[j - 1] == a[m - 1] ? 0 : 1
            let score = (previous[j], lastMatches, abs(j - m))
            if score < bestScore {
                bestScore = score
                best = j
            }
        }
        return (best, bestScore.0)
    }

    /// How many leading words of `new` repeat the last words of `confirmed` (2…5-word n-grams only;
    /// single words are left alone so genuine repeats like "very very" survive).
    static func repeatedHeadCount(confirmedTail confirmed: [HypothesisWord], new: [HypothesisWord]) -> Int {
        let limit = min(5, confirmed.count, new.count)
        guard limit >= 2 else { return 0 }
        for n in stride(from: limit, through: 2, by: -1) {
            let tail = confirmed.suffix(n).map(\.key)
            let head = new.prefix(n).map(\.key)
            if tail == head { return n }
        }
        return 0
    }

    // MARK: Hallucination filtering

    /// Phrases Whisper is known to invent on silence/noise. Only dropped when the audio under them is not speech.
    static let silenceHallucinations: Set<String> = [
        "thank you", "thank you very much", "thanks", "thanks for watching", "thank you for watching",
        "thanks for watching and see you next time", "please subscribe", "subscribe", "bye", "bye bye",
        "you", "so", "okay", "oh", "uh", "um", "hmm", "the end", "silence", "music",
        "subtitles by the amaraorg community", "transcription by castingwords",
    ]

    /// True for outputs such as "[BLANK_AUDIO]", "(music)", "*sigh*", "♪♪" that are never dictated text.
    static func isNonSpeechAnnotation(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return true }
        let stripped = trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "♪♫🎵🎶-–—.… "))
        if stripped.isEmpty { return true }
        let pairs: [(Character, Character)] = [("[", "]"), ("(", ")"), ("*", "*"), ("<", ">"), ("{", "}")]
        for (open, close) in pairs where stripped.first == open && stripped.last == close && stripped.count >= 2 {
            let inner = stripped.dropFirst().dropLast()
            if !inner.contains(open) && !inner.contains(close) { return true }
        }
        return false
    }

    /// Remove bracketed annotations embedded inside a segment ("Hello [MUSIC] there" → "Hello there").
    static func strippingAnnotations(_ text: String) -> String {
        let pattern = #"\s*(\[[^\[\]]*\]|\([^()]*\)|\*[^*]+\*|♪+)\s*"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return text }
        let range = NSRange(text.startIndex..., in: text)
        let replaced = regex.stringByReplacingMatches(in: text, range: range, withTemplate: " ")
        return replaced.replacingOccurrences(of: "  ", with: " ")
    }

    static func phraseKey(_ text: String) -> String {
        text.split(whereSeparator: { $0.isWhitespace }).map { normalize(String($0)) }
            .filter { !$0.isEmpty }.joined(separator: " ")
    }
}
