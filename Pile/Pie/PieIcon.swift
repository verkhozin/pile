import SwiftUI
import AppKit

/// What to render in a sector's icon slot.
enum PieIcon {
    /// SF Symbol — tintable, used for generic actions (Copy, Search, etc.).
    case symbol(String)

    /// Pull the app's icon from disk via NSWorkspace and render its real
    /// brand colors. Used for "send to / open in" destinations.
    case app(bundleID: String)

    /// Brand logo shipped inside Pile as an Assets.xcassets imageset.
    /// Used for web-only services that don't have a local .app to read from
    /// (Grok, Gemini, ChatGPT web, etc.). Value is the imageset name.
    case asset(String)

    /// Emoji glyph — for categorical or fun items.
    case emoji(String)
}

/// Renders a `PieIcon`, picking the right styling for each kind:
/// - SF Symbols and emoji follow `tintWhenHovered` because they're template-ish.
/// - App icons keep their brand colors and instead change opacity on hover so
///   the recognizable logo stays intact.
struct PieIconView: View {
    let icon: PieIcon
    let size: CGFloat
    let tintWhenHovered: Color
    let isHovered: Bool

    var body: some View {
        switch icon {
        case .symbol(let name):
            Image(systemName: name)
                .font(.system(size: size, weight: .medium))
                .foregroundStyle(isHovered ? tintWhenHovered : Color.primary.opacity(0.85))

        case .emoji(let glyph):
            Text(glyph)
                .font(.system(size: size))
                .opacity(isHovered ? 1.0 : 0.92)

        case .app(let bundleID):
            // App icons have built-in padding (logo ~70% of canvas) so they
            // look smaller than SF Symbols at the same nominal size. Scale up
            // to balance the optical weight.
            AppIconView(bundleID: bundleID, size: size * 2, isHovered: isHovered)

        case .asset(let name):
            // Bundled brand logos have less internal padding than .app icons,
            // so we don't double their size — but still bump 1.4x to read at
            // the same optical weight as SF Symbols.
            Image(name)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size * 1.4, height: size * 1.4)
                .opacity(isHovered ? 1.0 : 0.88)
        }
    }
}

/// Loads the app icon via `AppIconCache` once and renders it. Falls back to
/// `app.dashed` if the app isn't installed so the pie still looks coherent.
private struct AppIconView: View {
    let bundleID: String
    let size: CGFloat
    let isHovered: Bool

    @State private var nsImage: NSImage?

    var body: some View {
        Group {
            if let nsImage {
                Image(nsImage: nsImage)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
            } else {
                Image(systemName: "app.dashed")
                    .font(.system(size: size * 0.9, weight: .medium))
                    .foregroundStyle(Color.primary.opacity(0.5))
            }
        }
        .frame(width: size, height: size)
        .opacity(isHovered ? 1.0 : 0.88)
        .onAppear {
            nsImage = AppIconCache.icon(for: bundleID)
        }
    }
}

/// In-process cache for NSWorkspace icon lookups. Without it, the same
/// Notes/Things/Obsidian icons get re-fetched from disk on every pie open;
/// with it, only the first hit pays the I/O.
@MainActor
private enum AppIconCache {
    private static var cache: [String: NSImage] = [:]

    static func icon(for bundleID: String) -> NSImage? {
        if let cached = cache[bundleID] { return cached }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            return nil
        }
        let image = NSWorkspace.shared.icon(forFile: url.path)
        cache[bundleID] = image
        return image
    }
}
