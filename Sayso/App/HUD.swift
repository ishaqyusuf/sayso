import AppKit
import SwiftUI

enum HUDPhase: Equatable {
    case loading
    case listening
    case finishing
    case message(String)
}

@MainActor
final class HUDModel: ObservableObject {
    @Published var phase: HUDPhase = .listening
    @Published var level: Float = 0
    /// Recent confirmed text (already typed), shown dimmed for context.
    @Published var confirmedTail: String = ""
    /// Not-yet-final words, shown live.
    @Published var tentative: String = ""
    @Published var startedAt = Date()
}

/// Small floating pill at the bottom of the screen. Never takes focus,
/// so keystrokes keep going to the app the user is dictating into.
@MainActor
final class HUDController {
    let model = HUDModel()
    private var panel: NSPanel?
    private var hideWorkItem: DispatchWorkItem?

    func show(_ phase: HUDPhase) {
        hideWorkItem?.cancel()
        model.phase = phase
        if case .listening = phase {
            model.startedAt = Date()
            model.tentative = ""
            model.confirmedTail = ""
            model.level = 0
        }
        let panel = self.panel ?? makePanel()
        self.panel = panel
        position(panel)
        panel.orderFrontRegardless()
    }

    func flash(_ message: String, for seconds: TimeInterval = 1.8) {
        show(.message(message))
        hide(after: seconds)
    }

    func hide(after seconds: TimeInterval = 0) {
        hideWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.panel?.orderOut(nil) }
        hideWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    func appendConfirmed(_ text: String) {
        let combined = model.confirmedTail + text
        model.confirmedTail = String(combined.suffix(60))
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 56),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: true
        )
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        let host = NSHostingView(rootView: HUDView(model: model))
        host.frame = panel.contentRect(forFrameRect: panel.frame)
        panel.contentView = host
        return panel
    }

    private func position(_ panel: NSPanel) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        guard let frame = screen?.visibleFrame else { return }
        let size = panel.frame.size
        panel.setFrameOrigin(NSPoint(x: frame.midX - size.width / 2, y: frame.minY + 72))
    }
}

struct HUDView: View {
    @ObservedObject var model: HUDModel

    var body: some View {
        HStack(spacing: 12) {
            indicator
            content
                .frame(maxWidth: .infinity, alignment: .leading)
            if case .listening = model.phase {
                TimelineView(.periodic(from: .now, by: 1)) { ctx in
                    Text(elapsed(at: ctx.date))
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(width: 460, height: 56)
        .background(.regularMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.12)))
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder private var indicator: some View {
        switch model.phase {
        case .listening:
            LevelBars(level: model.level)
        case .loading, .finishing:
            ProgressView().controlSize(.small)
        case .message:
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
        }
    }

    @ViewBuilder private var content: some View {
        switch model.phase {
        case .loading:
            Text("Loading model…").foregroundStyle(.secondary)
        case .finishing:
            Text("Finishing…").foregroundStyle(.secondary)
        case .message(let text):
            Text(text)
        case .listening:
            if model.tentative.isEmpty && model.confirmedTail.isEmpty {
                Text("Listening…  double-tap ⌘ to finish, Esc to cancel")
                    .foregroundStyle(.secondary)
            } else {
                (Text(model.confirmedTail).foregroundColor(.secondary)
                    + Text(model.tentative.isEmpty ? "" : " " + model.tentative).foregroundColor(.primary))
                    .lineLimit(1)
                    .truncationMode(.head)
            }
        }
    }

    private func elapsed(at date: Date) -> String {
        let s = Int(date.timeIntervalSince(model.startedAt))
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

private struct LevelBars: View {
    let level: Float
    private let weights: [Float] = [0.5, 0.8, 1.0, 0.8, 0.5]
    /// Matches the app icon's coral bars (#FF9466 → #FF3D5A).
    static let coral = LinearGradient(
        colors: [Color(red: 1, green: 0.58, blue: 0.40), Color(red: 1, green: 0.24, blue: 0.35)],
        startPoint: .top, endPoint: .bottom)

    var body: some View {
        HStack(spacing: 3) {
            ForEach(weights.indices, id: \.self) { i in
                Capsule()
                    .fill(Self.coral)
                    .frame(width: 3, height: CGFloat(4 + 18 * min(1, level * weights[i])))
            }
        }
        .frame(width: 26, height: 24)
        .animation(.easeOut(duration: 0.08), value: level)
    }
}
