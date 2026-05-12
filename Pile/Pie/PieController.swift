import Combine

/// Bridge between the AppKit-side window controller and the SwiftUI pie view.
/// Lets external code (hotkey toggle, future global escape, etc.) request a
/// graceful, animated dismiss instead of yanking the panel offscreen.
final class PieController: ObservableObject {
    @Published var dismissRequested = false

    func requestDismiss() {
        dismissRequested = true
    }

    func reset() {
        dismissRequested = false
    }
}
