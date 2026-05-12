import SwiftUI

/// Small tooltip label, styled to match the pie's Liquid Glass aesthetic.
/// Appears outside the donut in the radial direction of the hovered sector.
struct PieTooltip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(Color.primary.opacity(0.95))
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background {
                Color.clear
                    .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            }
            .fixedSize()
    }
}
