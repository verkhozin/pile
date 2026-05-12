import AppKit
import Carbon.HIToolbox

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let pieWindow = PieWindowController()

    // Trigger: Cmd+L.
    private let hotKeyKeyCode: UInt32 = UInt32(kVK_ANSI_L)
    private let hotKeyModifiers: UInt32 = UInt32(cmdKey)

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Accessory: no Dock icon, no app menu bar — proper HUD behavior.
        NSApp.setActivationPolicy(.accessory)

        // Surface the AX permission dialog at launch instead of waiting for
        // the first action — gives the user time to grant before they expect
        // selection-substitution to work.
        SelectionGrabber.ensurePermission(prompt: true)

        pieWindow.setup()
        registerHotKey()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    private func registerHotKey() {
        HotKeyManager.shared.register(
            keyCode: hotKeyKeyCode,
            modifiers: hotKeyModifiers
        ) { [weak self] in
            self?.pieWindow.toggle()
        }
    }
}
