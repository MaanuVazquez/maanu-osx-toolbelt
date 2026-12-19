# maanu-osx-toolbelt

A native macOS menu bar app. Its first tool switches to your preferred audio input and output when they connect.

## Build and open

Use macOS 13 or later and a Swift 6 toolchain. Xcode Command Line Tools are sufficient.

1. Run `bash src/packaging/build-app.sh`.
2. Open `.build/maanu-osx-toolbelt.app`.
3. Click the hard hat in the menu bar and choose **Settings**.

For regular use, move the app to `/Applications` before you enable **Start at login**. If macOS asks for approval, use the link in Settings. Notifications also need macOS permission.

## Audio settings

Choose a preferred input or output. The app switches when that device connects and when the app starts with that device already connected. It does not undo manual changes while the device stays connected. Use **Apply Now** to switch immediately, even when auto-switch is off. Turn off **Pin volume to 100%** if you want to keep the device volume unchanged.

## Checks and packaging

- Unit check: `swift run audio-switch-check`.
- Built app smoke check: `bash tests/e2e/bundle-check.sh`.
- Build for Apple silicon and Intel: `bash src/packaging/build-app.sh --universal`.

The build script applies a local ad hoc signature. It does not sign with Developer ID or notarize the app.
