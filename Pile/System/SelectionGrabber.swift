import AppKit
import ApplicationServices
import Carbon.HIToolbox

/// Reads the currently selected text from the frontmost app.
///
/// Tries AX directly first (`kAXSelectedTextAttribute` on the focused element),
/// then falls back to simulating Cmd+C and reading the pasteboard. The
/// fallback works in apps where the selection lives outside the AX tree —
/// Safari, Chrome, Electron apps, etc.
///
/// Both paths require Accessibility permission in System Settings.
enum SelectionGrabber {
    static func currentSelection() -> String? {
        if let viaAX = readViaAX() {
            return viaAX
        }
        Log.info("AX direct returned nil, trying Cmd+C fallback")
        return readViaCopy()
    }

    /// Whether AX permission is currently granted. With `prompt: true` the
    /// system permission dialog appears if not granted.
    @discardableResult
    static func ensurePermission(prompt: Bool) -> Bool {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let opts = [key: prompt] as CFDictionary
        let trusted = AXIsProcessTrustedWithOptions(opts)
        Log.info("AX trusted = \(trusted)")
        return trusted
    }

    // MARK: - AX direct

    private static func readViaAX() -> String? {
        let systemWide = AXUIElementCreateSystemWide()

        guard let appAny = copyAttribute(systemWide, kAXFocusedApplicationAttribute) else {
            Log.info("AX no focused application")
            return nil
        }
        let app = appAny as! AXUIElement

        guard let elementAny = copyAttribute(app, kAXFocusedUIElementAttribute) else {
            Log.info("AX no focused UI element")
            return nil
        }
        let focused = elementAny as! AXUIElement

        guard let raw = copyAttribute(focused, kAXSelectedTextAttribute),
              let text = raw as? String,
              !text.isEmpty else {
            Log.info("AX focused element has no selected text")
            return nil
        }
        Log.info("AX got '\(text.prefix(60))'")
        return text
    }

    // MARK: - Cmd+C fallback (works in Safari, Chrome, Electron, etc.)

    private static func readViaCopy() -> String? {
        let pb = NSPasteboard.general
        let originalChangeCount = pb.changeCount
        let originalString = pb.string(forType: .string)

        sendCommandC()

        // Wait briefly for the focused app to put text on the pasteboard.
        let deadline = Date().addingTimeInterval(0.3)
        while pb.changeCount == originalChangeCount && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.01)
        }

        let copied = pb.string(forType: .string)

        // Restore the user's clipboard so we don't poison it.
        if pb.changeCount != originalChangeCount {
            pb.clearContents()
            if let originalString {
                pb.setString(originalString, forType: .string)
            }
        }

        guard let copied, !copied.isEmpty else {
            Log.info("copy fallback returned nothing (no selection or no AX)")
            return nil
        }
        Log.info("copy fallback got '\(copied.prefix(60))'")
        return copied
    }

    private static func sendCommandC() {
        let source = CGEventSource(stateID: .combinedSessionState)
        let cKey = CGKeyCode(kVK_ANSI_C)

        let down = CGEvent(keyboardEventSource: source, virtualKey: cKey, keyDown: true)
        down?.flags = .maskCommand
        let up = CGEvent(keyboardEventSource: source, virtualKey: cKey, keyDown: false)
        up?.flags = .maskCommand

        let location: CGEventTapLocation = .cghidEventTap
        down?.post(tap: location)
        up?.post(tap: location)
    }

    private static func copyAttribute(_ element: AXUIElement, _ attribute: String) -> AnyObject? {
        var value: AnyObject?
        let result = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
        return result == .success ? value : nil
    }
}
