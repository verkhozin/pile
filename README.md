<p align="center">
  <img src="docs/logo.png" alt="Pile" width="128" />
</p>

<h1 align="center">Pile</h1>

<p align="center">A radial pie menu for macOS — context menu rebuilt around motion, glow, and muscle memory.</p>

<p align="center">
  <img src="docs/demo.gif" alt="Pile in action" width="400" />
</p>

Press a hotkey and the pie blooms outward around the cursor. Hover a sector and it lights up with a neon ring, slides slightly outward, and shows its label after a short dwell. Click — or press the hotkey again — and the whole thing dissolves through a soft blur.

## Details that make it feel alive

- **Wave entrance** — sectors animate in with a 40ms-per-slice stagger, scaling up from 40% with a soft spring
- **Neon glow on hover** — radial gradient inside the slice, layered triple-shadow stroke on the inner arc
- **Liquid Glass backdrop** — every sector clips a real macOS 26 glass material as its background
- **Hover extract** — the active slice slides 10pt outward, separating from the donut
- **Dwell tooltip** — labels appear after 650ms so quick traversal stays silent
- **Haptic on sector boundaries** — alignment tap each time the cursor crosses into a new slice
- **Animated dismiss** — blur + opacity dissolve, also when triggered externally by the hotkey
- **Submenu navigation** — child sectors transition in with the same spring, a back arrow returns home

## What's inside

About 600 lines of Swift across three folders: `App` (window and lifecycle), `Pie` (the view, geometry, and icons), `System` (global hotkey, accessibility, haptic). The pie panel is a borderless `NSPanel` HUD hosting a SwiftUI view. Hit-testing uses static donut geometry so the visual hover-extract never causes flicker. Selection grabbing walks the Accessibility tree first and falls back to a Cmd+C round-trip with pasteboard restoration for apps where the selection lives outside AX (Safari, Chrome, Electron).

## Requirements

- macOS 26 (the Liquid Glass effect is a 26-only API)
- Xcode 16+

## Build & run

```bash
brew install xcodegen   # one time
xcodegen                # regenerate Pile.xcodeproj from project.yml
open Pile.xcodeproj     # then ⌘R in Xcode
```

The app launches as an accessory — no Dock icon, no menu-bar item. On first run macOS will ask for **Accessibility** permission; grant it in *System Settings → Privacy & Security → Accessibility* so the pie can read the active selection from the frontmost app.

Default trigger is **⌘L**. Press once to bloom the pie around the cursor; press again, click outside, or move the cursor far away to dismiss.

## Status

A visual exploration, not a shipped product. The demo set is hardcoded in `DemoItems.swift`; a settings UI, configurable hotkey, and on-disk customisation are the obvious next steps.

## License

MIT — see [LICENSE](LICENSE).
