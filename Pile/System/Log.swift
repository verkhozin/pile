import Foundation

/// Thin wrapper around NSLog that prefixes every line with "Pile: " so the
/// app's output is easy to filter out of the unified log stream. Prefer this
/// over raw NSLog in this codebase.
enum Log {
    static func info(_ message: @autoclosure () -> String) {
        NSLog("Pile: %@", message())
    }
}
