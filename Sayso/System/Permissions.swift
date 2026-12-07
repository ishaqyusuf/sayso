import AppKit
import ApplicationServices
import AVFoundation
import CoreGraphics

/// Permission checks, prompts and System Settings shortcuts. Nothing here changes settings by itself;
/// prompts only show the system dialog and the user decides.
enum Permissions {
    // MARK: Accessibility (required: event tap that can consume Esc, and posting keystrokes)

    static var isAccessibilityTrusted: Bool { AXIsProcessTrusted() }

    /// Shows the system "would like to control this computer" prompt if not yet trusted
    /// (macOS shows it once per app; after that it only returns the status).
    /// Returns the current trust state (the user's choice arrives later; poll or use `waitForAccessibility`).
    @discardableResult
    static func requestAccessibility() -> Bool {
        // String value of kAXTrustedCheckOptionPrompt (avoids the non-Sendable global in Swift 6).
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    /// Same as `requestAccessibility()`; name used by the app shell.
    @discardableResult
    static func promptForAccessibility() -> Bool { requestAccessibility() }

    /// Polls until Accessibility is granted or `timeout` passes. Returns the final state.
    static func waitForAccessibility(timeout: TimeInterval = 120, pollInterval: TimeInterval = 1) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !AXIsProcessTrusted() {
            if Date() >= deadline { return false }
            try? await Task.sleep(nanoseconds: UInt64(pollInterval * 1_000_000_000))
            if Task.isCancelled { return AXIsProcessTrusted() }
        }
        return true
    }

    /// Whether this process may post synthetic keyboard events (granted together with Accessibility).
    /// Without it `TextInserter` events are silently dropped by macOS.
    static var canPostEvents: Bool { CGPreflightPostEventAccess() }

    // MARK: Input Monitoring (only needed for listen-only taps; HotkeyMonitor's active tap uses Accessibility)

    static var hasInputMonitoring: Bool { CGPreflightListenEventAccess() }

    /// Shows the Input Monitoring prompt if not determined yet. Returns the current state.
    @discardableResult
    static func requestInputMonitoring() -> Bool { CGRequestListenEventAccess() }

    // MARK: Microphone

    static var microphoneStatus: AVAuthorizationStatus {
        AVCaptureDevice.authorizationStatus(for: .audio)
    }

    /// Asks for microphone access if not determined yet; returns whether access is granted.
    /// Needs `NSMicrophoneUsageDescription` in Info.plist.
    static func requestMicrophone() async -> Bool {
        switch microphoneStatus {
        case .authorized: return true
        case .denied, .restricted: return false
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                AVCaptureDevice.requestAccess(for: .audio) { continuation.resume(returning: $0) }
            }
        @unknown default: return false
        }
    }

    // MARK: System Settings

    enum SettingsPane: String, Sendable {
        case accessibility = "Privacy_Accessibility"
        case inputMonitoring = "Privacy_ListenEvent"
        case microphone = "Privacy_Microphone"
        /// Keyboard settings, e.g. to change the Siri/dictation shortcut that also uses double ⌘.
        case keyboard = "keyboard"
    }

    static func url(for pane: SettingsPane) -> URL {
        switch pane {
        case .keyboard:
            return URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension")!
        default:
            return URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane.rawValue)")!
        }
    }

    @discardableResult
    static func openSettings(_ pane: SettingsPane) -> Bool {
        NSWorkspace.shared.open(url(for: pane))
    }

    static func openAccessibilitySettings() { openSettings(.accessibility) }
    static func openInputMonitoringSettings() { openSettings(.inputMonitoring) }
    static func openMicrophoneSettings() { openSettings(.microphone) }
}
