import AppKit
import SwiftUI

@main
struct SaysoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuContent(controller: appDelegate.controller, history: HistoryStore.shared)
        } label: {
            MenuBarIcon(controller: appDelegate.controller)
        }
        .menuBarExtraStyle(.menu)

        Window("Sayso History", id: "history") {
            HistoryView(controller: appDelegate.controller, history: HistoryStore.shared)
        }
        .defaultSize(width: 560, height: 520)

        Settings {
            SettingsView(controller: appDelegate.controller, settings: AppSettings.shared)
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    lazy var controller = AppController(services: Wiring.makeServices())

    func applicationDidFinishLaunching(_ notification: Notification) {
        controller.launch()
    }
}

private struct MenuBarIcon: View {
    @ObservedObject var controller: AppController

    /// Template glyphs from Assets.xcassets (design/icon, "Caret Wave"):
    /// waveform + caret when idle, filled tile while listening, bars collapse to dots while processing.
    var body: some View {
        switch controller.state {
        case .listening: Image("MenuBarListening").accessibilityLabel("Sayso, listening")
        case .loadingModel, .finishing: Image("MenuBarProcessing").accessibilityLabel("Sayso, processing")
        case .idle: Image("MenuBarIdle").accessibilityLabel("Sayso")
        }
    }
}

private struct MenuContent: View {
    @ObservedObject var controller: AppController
    @ObservedObject var history: HistoryStore
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button(controller.state == .listening ? "Stop Dictation  (⌘⌘)" : "Start Dictation  (⌘⌘)") {
            controller.toggle()
        }
        .disabled(controller.state == .loadingModel || controller.state == .finishing)

        if let error = controller.lastError {
            Text("⚠️ \(error)")
        } else if !controller.modelReady {
            Text("Loading model…")
        }
        if !controller.hotkeyActive {
            Button("⚠️ Grant Accessibility to enable ⌘⌘…") { controller.promptAccessibility() }
        }

        Divider()

        if !history.entries.isEmpty {
            Text("Recent — click to copy")
            ForEach(history.entries.prefix(5)) { entry in
                Button(preview(entry.text)) { controller.copy(entry.text) }
            }
            Divider()
        }

        Button("History…") {
            NSApp.activate(ignoringOtherApps: true)
            openWindow(id: "history")
        }
        SettingsLink { Text("Settings…") }
            .keyboardShortcut(",")
        Divider()
        Button("Quit Sayso") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

    private func preview(_ text: String) -> String {
        let oneLine = text.replacingOccurrences(of: "\n", with: " ")
        return oneLine.count > 48 ? String(oneLine.prefix(48)) + "…" : oneLine
    }
}
