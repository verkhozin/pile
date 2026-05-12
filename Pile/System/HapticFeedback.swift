import AppKit

/// Thin wrapper around NSHapticFeedbackManager.
///
/// Calls are silently no-ops on hardware without haptic support, so it's safe
/// to call unconditionally.
enum HapticFeedback {
    /// Light "snap into a detent" tap — use on sector boundary crossings.
    static func alignment() {
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    /// Medium "state transition" feedback — use on selection / submenu navigation.
    static func levelChange() {
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
    }

    /// Generic subtle feedback.
    static func generic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
    }
}
