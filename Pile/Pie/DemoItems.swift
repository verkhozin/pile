import Foundation

/// Hardcoded sample pie items used until customization lands.
/// Will be replaced by a loaded-from-disk config in a future step.
extension PieItem {
    static let demo: [PieItem] = [
        PieItem(icon: .symbol("sparkles"), title: "AI", children: [
            PieItem(icon: .symbol("text.alignleft"), title: "Summarize"),
            PieItem(icon: .symbol("globe"), title: "Translate"),
            PieItem(icon: .symbol("wand.and.stars"), title: "Rewrite"),
            PieItem(icon: .symbol("questionmark.bubble"), title: "Ask"),
            PieItem(
                icon: .app(bundleID: "com.anthropic.claudefordesktop"),
                title: "Claude",
                action: .openApp(bundleID: "com.anthropic.claudefordesktop")
            ),
            PieItem(
                icon: .app(bundleID: "com.todesktop.230313mzl4w4u92"),
                title: "Cursor",
                action: .openApp(bundleID: "com.todesktop.230313mzl4w4u92")
            ),
            PieItem(
                icon: .asset("Brand-Grok"),
                title: "Grok",
                action: .url("https://grok.com/?q={text}")
            ),
            PieItem(
                icon: .asset("Brand-Gemini"),
                title: "Gemini",
                action: .url("https://gemini.google.com/app?q={text}")
            ),
        ]),
        PieItem(
            icon: .symbol("magnifyingglass"),
            title: "Search",
            action: .url("https://www.google.com/search?q={text}")
        ),
        PieItem(icon: .symbol("doc.on.doc"), title: "Copy"),
        PieItem(icon: .symbol("tray.and.arrow.down"), title: "Save", children: [
            PieItem(
                icon: .app(bundleID: "com.apple.Notes"),
                title: "Notes",
                action: .openApp(bundleID: "com.apple.Notes")
            ),
            PieItem(
                icon: .app(bundleID: "md.obsidian"),
                title: "Obsidian",
                action: .openApp(bundleID: "md.obsidian")
            ),
            PieItem(
                icon: .app(bundleID: "notion.id"),
                title: "Notion",
                action: .openApp(bundleID: "notion.id")
            ),
            PieItem(
                icon: .app(bundleID: "com.apple.reminders"),
                title: "Reminders",
                action: .openApp(bundleID: "com.apple.reminders")
            ),
            PieItem(
                icon: .asset("Brand-Bear"),
                title: "Bear",
                action: .url("bear://x-callback-url/create?text={text}")
            ),
        ]),
        PieItem(
            icon: .symbol("globe"),
            title: "Translate",
            action: .url("https://translate.google.com/?text={text}&op=translate")
        ),
        PieItem(icon: .symbol("square.and.arrow.up"), title: "Share"),
    ]
}
