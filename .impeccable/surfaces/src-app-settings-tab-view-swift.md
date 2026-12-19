---
version: 1
slug: "src-app-settings-tab-view-swift"
primary_target: "src/app/settings-tab-view.swift"
related_targets: ["src/app/main-window-view.swift","src/app/app-delegate.swift"]
---

# Surface Brief: maanu-osx-toolbelt (macOS Menu Bar App & Settings Window)

- **Scope**: Native macOS menu bar app (`NSStatusItem` + `NSMenu`) and tabbed `NSWindow` starting with the `Settings` tab, plus minimalistic worker helmet app icon and menu bar template icon.
- **Mode**: Operate (native macOS desktop utility).
- **Audience**: macOS users managing external USB microphones, DACs, and personal utilities.
- **Job**: Control launch-at-login, toggle automatic audio switching, pick preferred input and output devices, configure max-volume pinning and notifications, and trigger quick actions from the menu bar.
- **Constraints**: Native SwiftUI + AppKit via SwiftPM (no Xcode), direct CoreAudio with zero third-party deps, macOS HIG native controls, `LSUIElement` menu bar app, `src/` and `tests/` layout per `AGENTS.md`.

## Direction contract

- **THESIS:** A quiet, built-in-feeling macOS System Settings utility anchored in the menu bar by a minimalistic worker helmet; it refuses bloated custom-chrome Electron/dashboard wrappers and decorative status cards.
- **OWN-WORLD:** Native macOS appearance (automatic Light and Dark Mode), semantic system colors, `Form` with `.grouped` style, SF Pro typography, SF Symbols, native `NSMenu`, and a geometric monochrome/amber-accented minimalistic worker helmet emblem.
- **STORY:** The user clicks the worker helmet in the menu bar to see or toggle auto-switching immediately, or opens the tabbed Settings window to set launch-at-login, preferred input/output devices, volume pinning, and notifications with instant persistence.
- **FIRST VIEWPORT:** A resizable macOS Settings window with a narrow icon sidebar on the left. The right pane contains General and Audio Auto-Switch. Align the switches and device pickers on the right. Show the active device under its label on the left. Keep Apply Now on the last row.
- **FORM:** Hex sidebar layout with native macOS System Settings controls (`seed: none (pinned)` — user pinned: "following MacOS design system", "Built-in macOS System Settings feel", "Native NSMenu dropdown", "super minimalistic worker helmet").
- **FINISH:** "unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance"
