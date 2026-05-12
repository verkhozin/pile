import SwiftUI

@main
struct PileApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // No WindowGroup — the pie panel is created and managed by AppDelegate.
        // Settings scene exists only to satisfy the App protocol.
        Settings {
            EmptyView()
        }
    }
}
