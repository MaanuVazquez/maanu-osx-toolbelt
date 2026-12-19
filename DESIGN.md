# Design

The app uses native macOS controls. The menu bar contains the hard hat. The Settings window follows the Hex layout: a narrow sidebar with icon labels on the left and grouped options on the right. Settings is the first and only sidebar item.

## Settings

- Use a grouped form with two sections: General and Audio Auto-Switch.
- Use system typography, native switches and pickers, and the system accent color. Labels use the primary text style. Active devices and help text use the secondary style. Errors pair a warning symbol with text.
- Align the device pickers with the switches on the right. Show the active device below each row label on the left. Keep the preferred device in the picker when it is offline.
- Keep **Apply Now** next to its status message. Disable it when no preferred device is connected.

## Icon

The hard hat has three parts: a dome, a center ridge, and a brim. The app icon uses safety amber on graphite. The menu bar uses a monochrome template so macOS controls its contrast. Both versions use the same drawing in `src/core/helmet-icon.swift`.
