import ApplicationServices
import CoreGraphics
import Foundation

/// Global double-tap-⌘ trigger and Esc-to-cancel, built on a session-level `CGEventTap`.
///
/// - The tap runs on its own thread with its own run loop, so a busy main thread never delays
///   key timing or makes macOS disable the tap for slowness.
/// - `onTrigger` / `onCancel` are always delivered on the main thread.
/// - Only plain Esc (no ⌘ ⌃ ⌥ ⇧) is consumed, and only while `isSessionActive`; its auto-repeats
///   and key-up are consumed with it. Every other event passes through untouched.
/// - Events posted by `TextInserter` (tagged with `SyntheticEventTag`) are ignored.
final class HotkeyMonitor: HotkeyMonitoring, @unchecked Sendable {
    var onTrigger: (() -> Void)?
    var onCancel: (() -> Void)?

    var isSessionActive: Bool {
        get { lock.withLock { shared.isSessionActive } }
        set { lock.withLock { shared.isSessionActive = newValue } }
    }

    var triggerKey: TriggerKey {
        get { lock.withLock { shared.detector.triggerKey } }
        set { lock.withLock { shared.detector.triggerKey = newValue } }
    }

    /// Tap timing thresholds. Changing it resets any sequence in progress.
    var detectorConfiguration: DoubleTapDetector.Configuration {
        get { lock.withLock { shared.detector.configuration } }
        set { lock.withLock { shared.detector.configuration = newValue; shared.detector.reset() } }
    }

    /// True while the event tap is installed and enabled.
    var isRunning: Bool { lock.withLock { tap.map { CGEvent.tapIsEnabled(tap: $0) } ?? false } }

    static let escapeKeyCode: Int64 = 53

    private struct Shared {
        var detector: DoubleTapDetector
        var isSessionActive = false
        /// We consumed an Esc key-down; also consume its repeats and key-up.
        var swallowingEscape = false
    }

    private let lock = NSLock()
    private var shared: Shared
    private var tap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var tapRunLoop: CFRunLoop?
    private var tapThread: Thread?

    init(triggerKey: TriggerKey = .either, configuration: DoubleTapDetector.Configuration = .init()) {
        shared = Shared(detector: DoubleTapDetector(triggerKey: triggerKey, configuration: configuration))
    }

    deinit { stop() }

    /// Installs the event tap. Returns false if Accessibility isn't granted or the tap can't be created.
    /// Safe to call again (returns true if already running). Call from the main thread.
    @discardableResult
    func start() -> Bool {
        if lock.withLock({ tap != nil }) { return true }
        guard AXIsProcessTrusted() else { return false }

        let types: [CGEventType] = [.flagsChanged, .keyDown, .keyUp, .leftMouseDown, .rightMouseDown, .otherMouseDown]
        let mask = types.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << CGEventMask($1.rawValue)) }

        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: hotkeyTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }

        guard let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0) else {
            CFMachPortInvalidate(port)
            return false
        }

        let ready = DispatchSemaphore(value: 0)
        var threadRunLoop: CFRunLoop?
        let thread = Thread {
            threadRunLoop = CFRunLoopGetCurrent()
            CFRunLoopAddSource(threadRunLoop, source, .commonModes)
            ready.signal()
            CFRunLoopRun()
        }
        thread.name = "Sayso.HotkeyMonitor"
        thread.qualityOfService = .userInteractive
        thread.start()
        ready.wait()

        lock.withLock {
            tap = port
            runLoopSource = source
            tapRunLoop = threadRunLoop
            tapThread = thread
            shared.detector.reset()
            shared.swallowingEscape = false
        }
        CGEvent.tapEnable(tap: port, enable: true)
        return true
    }

    func stop() {
        let (port, source, runLoop) = lock.withLock { () -> (CFMachPort?, CFRunLoopSource?, CFRunLoop?) in
            defer { tap = nil; runLoopSource = nil; tapRunLoop = nil; tapThread = nil }
            return (tap, runLoopSource, tapRunLoop)
        }
        if let port { CGEvent.tapEnable(tap: port, enable: false) }
        if let runLoop {
            if let source { CFRunLoopRemoveSource(runLoop, source, .commonModes) }
            CFRunLoopStop(runLoop)
        }
        if let port { CFMachPortInvalidate(port) }
    }

    // MARK: - Tap thread

    fileprivate func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        let passThrough = Unmanaged.passUnretained(event)

        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let port = lock.withLock({ tap }) { CGEvent.tapEnable(tap: port, enable: true) }
            lock.withLock { shared.detector.reset(); shared.swallowingEscape = false }
            return passThrough
        default:
            break
        }

        // Our own typing / paste: never let it affect detection.
        if event.getIntegerValueField(.eventSourceUserData) == SyntheticEventTag.value {
            return passThrough
        }

        let now = ProcessInfo.processInfo.systemUptime
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)

        enum Outcome { case pass, swallow, trigger, cancel }

        let outcome: Outcome = lock.withLock {
            switch type {
            case .flagsChanged:
                let e = DoubleTapDetector.Event.modifierChanged(
                    keyCode: UInt16(truncatingIfNeeded: keyCode),
                    modifiers: ModifierKeys(cgFlags: event.flags))
                return shared.detector.handle(e, at: now) ? .trigger : .pass

            case .keyDown:
                _ = shared.detector.handle(.keyDown(keyCode: UInt16(truncatingIfNeeded: keyCode)), at: now)
                guard keyCode == Self.escapeKeyCode else { return .pass }
                if shared.swallowingEscape { return .swallow } // auto-repeat of a consumed Esc
                let plain = event.flags.isDisjoint(with: [.maskCommand, .maskControl, .maskAlternate, .maskShift])
                let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
                if shared.isSessionActive && plain && !isRepeat {
                    shared.swallowingEscape = true
                    return .cancel
                }
                return .pass

            case .keyUp:
                if keyCode == Self.escapeKeyCode && shared.swallowingEscape {
                    shared.swallowingEscape = false
                    return .swallow
                }
                return .pass

            default: // mouse down
                _ = shared.detector.handle(.otherInput, at: now)
                return .pass
            }
        }

        switch outcome {
        case .pass:
            return passThrough
        case .swallow:
            return nil
        case .trigger:
            DispatchQueue.main.async { [weak self] in self?.onTrigger?() }
            return passThrough
        case .cancel:
            DispatchQueue.main.async { [weak self] in self?.onCancel?() }
            return nil
        }
    }
}

private func hotkeyTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else { return Unmanaged.passUnretained(event) }
    let monitor = Unmanaged<HotkeyMonitor>.fromOpaque(userInfo).takeUnretainedValue()
    return monitor.handle(type: type, event: event)
}
