import SwiftUI

/// Color palette for the pie. Currently a single neon accent that drives
/// hover highlights, the inner-arc glow, and tooltip detail styling.
enum PieTheme {
    /// Electric cyan — placeholder neon. Easy to swap later.
    static let neon = Color(red: 0.45, green: 0.92, blue: 1.0)
}

/// Geometry constants — radii, distances, sizes. Tune the look from here
/// instead of hunting literals across PieMenuView / PieSectorView.
enum PieMetrics {
    static let outerRadius: CGFloat = 120
    static let innerRadius: CGFloat = 40

    /// Distance from center past which the cursor is considered "gone" and
    /// the pie auto-dismisses. ~80pt of buffer beyond the donut's outer edge.
    static let escapeDistance: CGFloat = 200

    /// How far a sector slides outward on hover.
    static let extractDistance: CGFloat = 10

    /// Angular gap between sectors. 0 = sectors meet exactly (donut looks
    /// like one solid ring). The cut becomes visible only on hover-slide.
    static let sectorGap: CGFloat = 0

    static let iconSize: CGFloat = 24

    /// Radial distance from the outer arc at which a tooltip is anchored.
    static let tooltipRadialOffset: CGFloat = 28

    /// Inset from the outer arc for the submenu indicator dot.
    static let submenuDotInset: CGFloat = 6
    static let submenuDotSize: CGFloat = 3
}

/// Named animations and durations. Centralizing keeps motion consistent and
/// makes one knob change ripple across the whole pie.
enum PieAnimation {
    /// How long the cursor must rest on a sector before its tooltip appears.
    static let tooltipDwell: Duration = .milliseconds(650)

    /// Duration of the blur/opacity dissolve when the pie hides. Must match
    /// the dispatch delay PieMenuView waits before calling onDismiss.
    static let exitDuration: Double = 0.18

    /// Overall hover transition applied at the pie root.
    static let hover: Animation = .easeOut(duration: 0.12)

    /// Per-sector opacity transition (gradient, inner arc).
    static let sectorHover: Animation = .easeOut(duration: 0.14)

    /// Per-sector outward-slide spring.
    static let sectorSlide: Animation = .spring(response: 0.34, dampingFraction: 0.62)

    /// Submenu push / back spring.
    static let navigation: Animation = .spring(response: 0.32, dampingFraction: 0.78)

    static let tooltipShow: Animation = .easeOut(duration: 0.18)
    static let tooltipHide: Animation = .easeOut(duration: 0.10)
    static let dismiss: Animation = .easeOut(duration: exitDuration)

    /// Delay between consecutive sectors during the wave entrance.
    static let sectorEntranceStagger: Double = 0.04

    /// Wave-entrance spring for the sector at the given index.
    static func sectorEntrance(at index: Int) -> Animation {
        .spring(response: 0.5, dampingFraction: 0.55)
            .delay(Double(index) * sectorEntranceStagger)
    }
}
