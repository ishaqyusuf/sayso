import CoreGraphics
import Foundation

/// Modifier keys as the detector sees them. Built from `CGEventFlags` in the event tap, or by hand in tests.
struct ModifierKeys: OptionSet, Sendable, Hashable {
    let rawValue: UInt32
    init(rawValue: UInt32) { self.rawValue = rawValue }

    /// Device-independent ⌘ (`CGEventFlags.maskCommand`).
    static let command = ModifierKeys(rawValue: 1 << 0)
    /// Device-dependent left ⌘ (NX_DEVICELCMDKEYMASK).
    static let leftCommand = ModifierKeys(rawValue: 1 << 1)
    /// Device-dependent right ⌘ (NX_DEVICERCMDKEYMASK).
    static let rightCommand = ModifierKeys(rawValue: 1 << 2)
    static let shift = ModifierKeys(rawValue: 1 << 3)
    static let control = ModifierKeys(rawValue: 1 << 4)
    static let option = ModifierKeys(rawValue: 1 << 5)

    /// Modifiers that must not be held during a ⌘ tap.
    static let disqualifying: ModifierKeys = [.shift, .control, .option]

    /// Raw device-dependent bits from IOLLEvent.h.
    static let deviceLeftCommandMask: UInt64 = 0x0000_0008
    static let deviceRightCommandMask: UInt64 = 0x0000_0010

    init(cgFlags: CGEventFlags) {
        var m: ModifierKeys = []
        if cgFlags.contains(.maskCommand) { m.insert(.command) }
        if cgFlags.rawValue & Self.deviceLeftCommandMask != 0 { m.insert(.leftCommand) }
        if cgFlags.rawValue & Self.deviceRightCommandMask != 0 { m.insert(.rightCommand) }
        if cgFlags.contains(.maskShift) { m.insert(.shift) }
        if cgFlags.contains(.maskControl) { m.insert(.control) }
        if cgFlags.contains(.maskAlternate) { m.insert(.option) }
        self = m
    }
}

/// Recognizes a double tap of ⌘ alone: press + release, twice, with nothing else in between.
///
/// Pure value type: feed it events with timestamps (seconds, any monotonic clock) and it returns
/// `true` from `handle(_:at:)` exactly when the second tap is released.
///
/// Rules:
/// - each tap (press → release) must last at most `maxTapDuration`;
/// - the second press must come within `maxGapBetweenTaps` of the first release;
/// - both taps must be the same physical ⌘ key, and allowed by `triggerKey`;
/// - any key down, mouse input, other modifier (⇧ ⌃ ⌥ fn ⇪), or the other ⌘ resets it,
///   so ⌘C, ⌘V, ⌘Tab and ⌘-click never trigger;
/// - a held ⌘ (release later than `maxTapDuration`) resets it.
/// A triple tap triggers once; the third tap starts a new sequence.
struct DoubleTapDetector: Sendable {
    struct Configuration: Sendable, Equatable {
        /// Longest a single ⌘ press may last to count as a tap.
        var maxTapDuration: TimeInterval = 0.25
        /// Longest gap between the first release and the second press.
        var maxGapBetweenTaps: TimeInterval = 0.35

        init(maxTapDuration: TimeInterval = 0.25, maxGapBetweenTaps: TimeInterval = 0.35) {
            self.maxTapDuration = maxTapDuration
            self.maxGapBetweenTaps = maxGapBetweenTaps
        }
    }

    enum Event: Sendable, Equatable {
        /// A `flagsChanged` event: `keyCode` is the modifier key that changed, `modifiers` the state after the change.
        case modifierChanged(keyCode: UInt16, modifiers: ModifierKeys)
        /// Any key pressed (including Esc and auto-repeat).
        case keyDown(keyCode: UInt16)
        /// Mouse click or any other input that should break a sequence.
        case otherInput
    }

    static let leftCommandKeyCode: UInt16 = 55
    static let rightCommandKeyCode: UInt16 = 54

    var configuration: Configuration
    var triggerKey: TriggerKey {
        didSet { if triggerKey != oldValue { reset() } }
    }

    private enum State: Equatable, Sendable {
        case idle
        case firstDown(key: UInt16, at: TimeInterval)
        case firstUp(key: UInt16, at: TimeInterval)
        case secondDown(key: UInt16, at: TimeInterval)
    }

    private var state: State = .idle

    init(triggerKey: TriggerKey = .either, configuration: Configuration = Configuration()) {
        self.triggerKey = triggerKey
        self.configuration = configuration
    }

    /// True while a sequence is in progress (useful for debugging / tests).
    var isIdle: Bool { state == .idle }

    mutating func reset() { state = .idle }

    /// Feed one event. Returns true when a double tap has just completed.
    mutating func handle(_ event: Event, at time: TimeInterval) -> Bool {
        switch event {
        case .keyDown, .otherInput:
            reset()
            return false

        case let .modifierChanged(keyCode, modifiers):
            guard keyCode == Self.leftCommandKeyCode || keyCode == Self.rightCommandKeyCode else {
                // ⇧ ⌃ ⌥ fn ⇪ or any other modifier key changed.
                reset()
                return false
            }
            let isLeft = keyCode == Self.leftCommandKeyCode
            let ownSide: ModifierKeys = isLeft ? .leftCommand : .rightCommand
            let otherSide: ModifierKeys = isLeft ? .rightCommand : .leftCommand
            let hasDeviceBits = !modifiers.isDisjoint(with: [.leftCommand, .rightCommand])
            let isDown = hasDeviceBits ? modifiers.contains(ownSide) : modifiers.contains(.command)

            if !modifiers.isDisjoint(with: ModifierKeys.disqualifying) || modifiers.contains(otherSide) || !allows(keyCode) {
                reset()
                return false
            }
            return isDown ? press(keyCode, at: time) : release(keyCode, at: time)
        }
    }

    private func allows(_ keyCode: UInt16) -> Bool {
        switch triggerKey {
        case .either: return true
        case .left: return keyCode == Self.leftCommandKeyCode
        case .right: return keyCode == Self.rightCommandKeyCode
        }
    }

    private mutating func press(_ key: UInt16, at time: TimeInterval) -> Bool {
        if case let .firstUp(k, upAt) = state, k == key, time - upAt <= configuration.maxGapBetweenTaps, time >= upAt {
            state = .secondDown(key: key, at: time)
        } else {
            // Idle, too slow, other key, or an inconsistent state: this press starts a new sequence.
            state = .firstDown(key: key, at: time)
        }
        return false
    }

    private mutating func release(_ key: UInt16, at time: TimeInterval) -> Bool {
        switch state {
        case let .firstDown(k, downAt) where k == key && time - downAt <= configuration.maxTapDuration:
            state = .firstUp(key: key, at: time)
            return false
        case let .secondDown(k, downAt) where k == key && time - downAt <= configuration.maxTapDuration:
            state = .idle
            return true
        default:
            // Held too long, or a release we didn't see the press of.
            state = .idle
            return false
        }
    }
}
