import SwiftUI
import CoreGraphics

enum PieGeometry {
    /// Returns the start and end angle of sector `index` out of `total`.
    /// Sector 0 is centered at the top (12 o'clock), sectors proceed clockwise.
    static func angleRange(forSector index: Int, of total: Int) -> (start: Angle, end: Angle) {
        let sectorAngle = 2 * .pi / Double(total)
        let topOffset = -Double.pi / 2
        let center = topOffset + Double(index) * sectorAngle
        let start = center - sectorAngle / 2
        let end = center + sectorAngle / 2
        return (Angle(radians: start), Angle(radians: end))
    }

    static func centerAngle(forSector index: Int, of total: Int) -> Angle {
        let sectorAngle = 2 * .pi / Double(total)
        return Angle(radians: -Double.pi / 2 + Double(index) * sectorAngle)
    }

    /// Hit-test a point against the donut, returning the sector index it falls into.
    static func sectorIndex(
        for point: CGPoint,
        center: CGPoint,
        sectorCount: Int,
        innerRadius: CGFloat,
        outerRadius: CGFloat,
        slack: CGFloat = 8
    ) -> Int? {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let r = hypot(dx, dy)
        guard r >= innerRadius - slack, r <= outerRadius + slack else { return nil }

        // Shift so 0 = top (12 o'clock). atan2 returns -π…π with 0 = right.
        var theta = atan2(dy, dx) + .pi / 2
        let twoPi = 2 * Double.pi
        theta = theta.truncatingRemainder(dividingBy: twoPi)
        if theta < 0 { theta += twoPi }

        let sectorAngle = twoPi / Double(sectorCount)
        // Each sector is centered at index * sectorAngle, so shift by half to align bins.
        let shifted = (theta + sectorAngle / 2).truncatingRemainder(dividingBy: twoPi)
        return Int(shifted / sectorAngle) % sectorCount
    }

    /// Annular sector path (donut slice / trapezoid in polar coordinates).
    static func annularSectorPath(
        in rect: CGRect,
        innerRadius: CGFloat,
        outerRadius: CGFloat,
        startAngle: Angle,
        endAngle: Angle,
        gap: CGFloat = 0
    ) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)

        // Apply a small angular gap between sectors so they don't visually merge.
        let gapAngle = gap > 0 ? Angle(radians: Double(gap) / Double(outerRadius)) : .zero
        let s = startAngle + gapAngle
        let e = endAngle - gapAngle

        let p1 = pointOn(circle: center, radius: outerRadius, angle: s)
        path.move(to: p1)
        path.addArc(center: center, radius: outerRadius, startAngle: s, endAngle: e, clockwise: false)
        let p2 = pointOn(circle: center, radius: innerRadius, angle: e)
        path.addLine(to: p2)
        path.addArc(center: center, radius: innerRadius, startAngle: e, endAngle: s, clockwise: true)
        path.closeSubpath()
        return path
    }

    /// Just the inner arc of a sector — the bright neon strip.
    static func innerArcPath(
        in rect: CGRect,
        radius: CGFloat,
        startAngle: Angle,
        endAngle: Angle,
        gap: CGFloat = 0
    ) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let gapAngle = gap > 0 ? Angle(radians: Double(gap) / Double(radius)) : .zero
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle + gapAngle,
            endAngle: endAngle - gapAngle,
            clockwise: false
        )
        return path
    }

    static func pointOn(circle center: CGPoint, radius: CGFloat, angle: Angle) -> CGPoint {
        CGPoint(
            x: center.x + radius * CGFloat(cos(angle.radians)),
            y: center.y + radius * CGFloat(sin(angle.radians))
        )
    }
}
