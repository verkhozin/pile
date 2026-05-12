import SwiftUI

struct PieSectorView: View {
    let index: Int
    let total: Int
    let item: PieItem
    let rect: CGRect
    let isHovered: Bool

    /// Drives the staggered wave entrance — flips to true in onAppear, the
    /// .animation(value: appeared) modifier below animates scale + opacity.
    @State private var appeared = false

    var body: some View {
        let (startAngle, endAngle) = PieGeometry.angleRange(forSector: index, of: total)
        let sectorPath = PieGeometry.annularSectorPath(
            in: rect,
            innerRadius: PieMetrics.innerRadius,
            outerRadius: PieMetrics.outerRadius,
            startAngle: startAngle,
            endAngle: endAngle,
            gap: PieMetrics.sectorGap
        )
        let centerAngle = PieGeometry.centerAngle(forSector: index, of: total)
        let iconRadius = (PieMetrics.innerRadius + PieMetrics.outerRadius) / 2
        let iconCenter = PieGeometry.pointOn(
            circle: CGPoint(x: rect.midX, y: rect.midY),
            radius: iconRadius,
            angle: centerAngle
        )

        // Outward radial offset on hover. Hit testing in PieMenuView uses static
        // geometry, so this is purely visual — no hover flicker as the slice moves.
        let extract = isHovered ? PieMetrics.extractDistance : 0
        let offsetX = extract * CGFloat(cos(centerAngle.radians))
        let offsetY = extract * CGFloat(sin(centerAngle.radians))

        ZStack {
            // 1) Hover radial gradient — bright at inner arc, fading outward.
            sectorPath
                .fill(
                    RadialGradient(
                        gradient: Gradient(stops: [
                            .init(color: PieTheme.neon.opacity(isHovered ? 0.55 : 0.0), location: 0.0),
                            .init(color: PieTheme.neon.opacity(isHovered ? 0.18 : 0.0), location: 0.55),
                            .init(color: PieTheme.neon.opacity(0.0), location: 1.0),
                        ]),
                        center: .center,
                        startRadius: PieMetrics.innerRadius,
                        endRadius: PieMetrics.outerRadius
                    )
                )
                .blur(radius: isHovered ? 2 : 0)

            // 2) Bright inner arc — the "near edge" neon strip. Always rendered
            //    so the parent .animation(value: isHovered) can fade its opacity
            //    smoothly instead of popping in/out via if-branch insertion.
            PieGeometry.innerArcPath(
                in: rect,
                radius: PieMetrics.innerRadius,
                startAngle: startAngle,
                endAngle: endAngle,
                gap: PieMetrics.sectorGap
            )
            .stroke(
                PieTheme.neon.opacity(isHovered ? 1.0 : 0.0),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
            .shadow(color: PieTheme.neon.opacity(isHovered ? 0.9 : 0.0), radius: 4)
            .shadow(color: PieTheme.neon.opacity(isHovered ? 0.6 : 0.0), radius: 12)
            .shadow(color: PieTheme.neon.opacity(isHovered ? 0.3 : 0.0), radius: 24)

            // 3) Icon — PieIconView handles SF Symbols, app icons, and emoji
            //    differently (template tint vs full-color brand colors).
            PieIconView(
                icon: item.icon,
                size: PieMetrics.iconSize,
                tintWhenHovered: PieTheme.neon,
                isHovered: isHovered
            )
            .shadow(color: isHovered ? PieTheme.neon.opacity(0.7) : .clear, radius: 8)
            .position(iconCenter)

            // 4) Submenu indicator — small dot at outer edge for items
            //    that have children.
            if item.hasChildren {
                let dotCenter = PieGeometry.pointOn(
                    circle: CGPoint(x: rect.midX, y: rect.midY),
                    radius: PieMetrics.outerRadius - PieMetrics.submenuDotInset,
                    angle: centerAngle
                )
                Circle()
                    .fill(isHovered ? PieTheme.neon : Color.primary.opacity(0.45))
                    .frame(width: PieMetrics.submenuDotSize, height: PieMetrics.submenuDotSize)
                    .position(dotCenter)
            }
        }
        .background {
            // Liquid Glass (macOS 26) as the slice's backdrop, clipped to the
            // sector path. Putting it in `.background` instead of as a ZStack
            // sibling guarantees it renders behind the gradient/arc/icon and
            // doesn't get pulled into a different rendering layer.
            Color.clear
                .glassEffect(.regular, in: sectorPath)
        }
        .animation(PieAnimation.sectorHover, value: isHovered)
        .offset(x: offsetX, y: offsetY)
        .animation(PieAnimation.sectorSlide, value: isHovered)
        .scaleEffect(appeared ? 1.0 : 0.4)
        .opacity(appeared ? 1.0 : 0.0)
        .animation(PieAnimation.sectorEntrance(at: index), value: appeared)
        .onAppear { appeared = true }
    }
}
