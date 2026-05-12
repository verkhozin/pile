import AppKit

/// What happens when the user clicks a leaf item in the pie.
///
/// Only the cases that work without elevated permissions are wired up right
/// now. `.hotkey`, `.appleScript`, `.shell` etc. will be added once the app
/// is bundled as a proper `.app` with AX/Automation entitlements.
enum PieAction {
    /// Open a URL — handles `https://`, app URL schemes (`things:///`,
    /// `obsidian://`, `mailto:`), file URLs, etc. No permissions needed.
    case url(String)

    /// Launch or focus an app by bundle identifier.
    case openApp(bundleID: String)

    /// No-op — used for parent items whose only role is to open a submenu.
    case none
}

enum PieActionPerformer {
    static func perform(_ action: PieAction) {
        switch action {
        case .url(let template):
            performURL(template)
        case .openApp(let bundleID):
            performOpenApp(bundleID: bundleID)
        case .none:
            break
        }
    }

    private static func performURL(_ template: String) {
        let resolved: String
        if template.contains("{text}") {
            // Triggers the AX permission prompt on first use if not granted.
            SelectionGrabber.ensurePermission(prompt: true)
            let selection = SelectionGrabber.currentSelection() ?? ""
            let encoded = selection
                .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            resolved = template.replacingOccurrences(of: "{text}", with: encoded)
        } else {
            resolved = template
        }

        guard let url = URL(string: resolved) else {
            Log.info("invalid URL after substitution: \(resolved)")
            return
        }
        NSWorkspace.shared.open(url)
    }

    private static func performOpenApp(bundleID: String) {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            Log.info("app not installed for bundle ID: \(bundleID)")
            return
        }
        let config = NSWorkspace.OpenConfiguration()
        NSWorkspace.shared.openApplication(at: url, configuration: config) { _, error in
            if let error {
                Log.info("failed to open \(bundleID): \(error.localizedDescription)")
            }
        }
    }
}
