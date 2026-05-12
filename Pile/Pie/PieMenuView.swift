import SwiftUI

struct PieMenuView: View {
    let items: [PieItem]
    let onDismiss: () -> Void

    @ObservedObject var controller: PieController

    /// Stack of submenu levels currently open. Empty = root.
    @State private var navigationStack: [[PieItem]] = []
    @State private var hoveredIndex: Int? = nil
    @State private var dismissing = false

    /// Sector index whose tooltip is currently visible. Nil while the dwell
    /// timer is still counting (so tooltips don't pop instantly on hover).
    @State private var tooltipIndex: Int? = nil
    @State private var tooltipTask: Task<Void, Never>?

    private var currentItems: [PieItem] {
        navigationStack.last ?? items
    }

    private var canGoBack: Bool { !navigationStack.isEmpty }

    var body: some View {
        GeometryReader { geo in
            let rect = CGRect(origin: .zero, size: geo.size)
            let center = CGPoint(x: rect.midX, y: rect.midY)

            ZStack {
                // Hit-test catcher — needs >0 alpha for the non-opaque panel
                // to receive clicks in transparent regions.
                Color.black.opacity(0.001)

                ForEach(Array(currentItems.enumerated()), id: \.element.id) { i, item in
                    PieSectorView(
                        index: i,
                        total: currentItems.count,
                        item: item,
                        rect: rect,
                        isHovered: hoveredIndex == i
                    )
                    // Insertion is handled by PieSectorView.onAppear (staggered
                    // wave entrance). Removal uses a quick scale/opacity fade.
                    .transition(.asymmetric(
                        insertion: .identity,
                        removal: .scale(scale: 0.85).combined(with: .opacity)
                    ))
                }

                if canGoBack {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.primary.opacity(0.6))
                        .padding(10)
                        .contentShape(Circle())
                        .onTapGesture { goBack() }
                        .transition(.scale.combined(with: .opacity))
                }

                if let i = tooltipIndex, currentItems.indices.contains(i) {
                    let item = currentItems[i]
                    let angle = PieGeometry.centerAngle(forSector: i, of: currentItems.count)
                    let pos = PieGeometry.pointOn(
                        circle: center,
                        radius: PieMetrics.outerRadius + PieMetrics.tooltipRadialOffset,
                        angle: angle
                    )
                    PieTooltip(text: item.title)
                        .position(pos)
                        // .id ties the transition to the index — moving to a
                        // different sector treats it as a new tooltip, so we
                        // get a clean fade-out + fade-in instead of a slide.
                        .id(i)
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                        .allowsHitTesting(false)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .blur(radius: dismissing ? 16 : 0)
            .opacity(dismissing ? 0 : 1)
            .animation(PieAnimation.dismiss, value: dismissing)
            .allowsHitTesting(!dismissing)
            .onContinuousHover { phase in
                guard !dismissing else { return }
                switch phase {
                case .active(let location):
                    let r = hypot(location.x - center.x, location.y - center.y)
                    if r > PieMetrics.escapeDistance {
                        dismiss()
                        return
                    }
                    let newIndex = PieGeometry.sectorIndex(
                        for: location,
                        center: center,
                        sectorCount: currentItems.count,
                        innerRadius: PieMetrics.innerRadius,
                        outerRadius: PieMetrics.outerRadius
                    )
                    if newIndex != hoveredIndex {
                        if newIndex != nil {
                            HapticFeedback.alignment()
                        }
                        scheduleTooltip(for: newIndex)
                    }
                    hoveredIndex = newIndex
                case .ended:
                    // Cursor left the entire panel area.
                    dismiss()
                }
            }
            .onTapGesture(coordinateSpace: .local) { location in
                handleTap(at: location, center: center)
            }
            .animation(PieAnimation.hover, value: hoveredIndex)
            .onChange(of: controller.dismissRequested) { _, requested in
                // External dismiss request (e.g. hotkey toggle while visible).
                // Run the full animated dismiss instead of an instant orderOut.
                if requested && !dismissing {
                    dismiss()
                }
            }
        }
    }

    private func handleTap(at location: CGPoint, center: CGPoint) {
        guard !dismissing else { return }

        let index = PieGeometry.sectorIndex(
            for: location,
            center: center,
            sectorCount: currentItems.count,
            innerRadius: PieMetrics.innerRadius,
            outerRadius: PieMetrics.outerRadius
        )

        if let i = index {
            let item = currentItems[i]
            if let kids = item.children, !kids.isEmpty {
                HapticFeedback.alignment()
                clearTooltip()
                withAnimation(PieAnimation.navigation) {
                    navigationStack.append(kids)
                    hoveredIndex = nil
                }
            } else {
                HapticFeedback.alignment()
                PieActionPerformer.perform(item.action)
                dismiss()
            }
        } else {
            // Tap missed every sector. Two cases:
            //  - Beyond outer radius → user wants to close the pie.
            //  - Inside the donut hole (and not on the back icon, which has
            //    its own tap gesture) → ignore.
            let r = hypot(location.x - center.x, location.y - center.y)
            if r > PieMetrics.outerRadius {
                dismiss()
            }
        }
    }

    private func goBack() {
        guard !dismissing else { return }
        HapticFeedback.alignment()
        clearTooltip()
        withAnimation(PieAnimation.navigation) {
            navigationStack.removeLast()
            hoveredIndex = nil
        }
    }

    private func dismiss() {
        guard !dismissing else { return }
        clearTooltip()
        dismissing = true
        // The .animation(value: dismissing) modifier above runs the blur+opacity
        // dissolve. After it settles, hand off to the panel-level hide.
        DispatchQueue.main.asyncAfter(deadline: .now() + PieAnimation.exitDuration) {
            navigationStack.removeAll()
            hoveredIndex = nil
            onDismiss()
        }
    }

    /// Hide any visible tooltip immediately and arm a fresh dwell timer for
    /// the new sector (or none if the cursor moved off the donut).
    private func scheduleTooltip(for newIndex: Int?) {
        tooltipTask?.cancel()
        if tooltipIndex != nil {
            withAnimation(PieAnimation.tooltipHide) {
                tooltipIndex = nil
            }
        }
        guard let target = newIndex else { return }

        tooltipTask = Task { @MainActor in
            try? await Task.sleep(for: PieAnimation.tooltipDwell)
            guard !Task.isCancelled else { return }
            guard hoveredIndex == target else { return }
            withAnimation(PieAnimation.tooltipShow) {
                tooltipIndex = target
            }
        }
    }

    private func clearTooltip() {
        tooltipTask?.cancel()
        tooltipTask = nil
        if tooltipIndex != nil {
            tooltipIndex = nil
        }
    }
}
