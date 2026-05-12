import AppKit
import SwiftUI

/// Owns the pie's NSPanel — its setup, visibility, and screen positioning.
/// AppDelegate creates one of these once and asks it to toggle on hotkey.
final class PieWindowController {
    private var panel: NSPanel?

    /// Bridge to the SwiftUI view so a hotkey-triggered close runs the same
    /// animated dissolve as a click-outside dismiss.
    private let controller = PieController()

    private let windowSize = NSSize(width: 480, height: 480)

    func setup() {
        let panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: windowSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .popUpMenu
        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary,
            .transient,
        ]
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        // Content view is built fresh on each show() so onAppear fires and
        // entrance animation plays every time.
        panel.orderOut(nil)
        self.panel = panel
    }

    func toggle() {
        guard let panel else { return }
        if panel.isVisible {
            // Ask the SwiftUI view to run its animated dissolve. It calls
            // back into hide() via the onDismiss closure once it's done.
            controller.requestDismiss()
        } else {
            show()
        }
    }

    func show() {
        guard let panel else { return }
        controller.reset()
        panel.contentView = NSHostingView(
            rootView: PieMenuView(
                items: PieItem.demo,
                onDismiss: { [weak self] in
                    self?.hide()
                },
                controller: controller
            )
        )
        positionAtCursor(panel)
        panel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    /// Position the panel so its center sits at the current mouse location,
    /// clamped to the active screen so it never spills off the edge.
    private func positionAtCursor(_ window: NSWindow) {
        let mouse = NSEvent.mouseLocation
        var origin = CGPoint(
            x: mouse.x - windowSize.width / 2,
            y: mouse.y - windowSize.height / 2
        )

        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        if let visible = screen?.visibleFrame {
            origin.x = min(max(origin.x, visible.minX), visible.maxX - windowSize.width)
            origin.y = min(max(origin.y, visible.minY), visible.maxY - windowSize.height)
        }
        window.setFrameOrigin(origin)
    }
}
