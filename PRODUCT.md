# Product

<!-- impeccable:product-schema 1 -->

## Platform

macOS

## Stack

SwiftUI + AppKit via SwiftPM (native macOS `.app` bundle, no Xcode required)

## Users

- Primary user: The author on macOS, managing external audio gear (USB microphones, DACs, headphones) and personal system utilities.
- Secondary users: Open-source macOS users who want a lightweight, native menu bar toolbelt with automatic audio device switching.

## Product Purpose

`maanu-osx-toolbelt` is a native macOS menu bar app that brings personal macOS utilities into one place. Its first capability replaces the standalone `audio-defaults` LaunchAgent daemon: it watches CoreAudio device events in-process, switches default input and output devices when preferred devices connect, pins their volume to maximum, and provides a tabbed macOS settings window plus quick menu bar access.

## Positioning

A minimal, native macOS toolbelt built directly on CoreAudio, SwiftUI, and AppKit with zero third-party audio dependencies. It lives quietly in the menu bar and only acts when preferred hardware connects, without fighting manual user overrides.

## Operating Context

- Runs continuously on macOS as a menu bar app (`LSUIElement` / status bar item) with no Dock icon by default.
- Opens a tabbed macOS window on demand from the menu bar icon.
- Optional launch at login so the utility starts automatically on system startup.
- Built via SwiftPM (`swift build`) and packaged as a macOS `.app` bundle (no Xcode dependency).
- Production code lives under `src/`; black-box unit and end-to-end tests live under `tests/`.

## Capabilities and Constraints

- **Menu bar tray**: Persistent status bar icon (minimalistic worker helmet) with quick access to enable/disable auto-switching, inspect/apply preferred devices, open the Settings window, and quit.
- **Tabbed window (macOS design system)**: Structured for multiple toolbelt tabs; starts with the **Settings** tab only.
- **Settings tab**:
  - Toggle launch at login through macOS Login Items.
  - Toggle automatic audio device switching on or off.
  - Choose preferred default input device from the list of existing macOS input devices.
  - Choose preferred default output device from the list of existing macOS output devices.
- **In-process CoreAudio engine** (replaces standalone `audio-defaults` LaunchAgent):
  - Uses CoreAudio directly with no third-party dependencies.
  - Applies preferred devices at startup (when auto-switching is enabled) and whenever a preferred device newly connects.
  - Does not override manual device changes while a preferred device remains connected.
  - Provides separate controls for maximum volume and switch notifications.
  - Matches devices by exact CoreAudio device name string.
- **Engineering rules (`AGENTS.md`)**:
  - Production source under `src/`, tests under `tests/`.
  - Black-box unit tests against public interfaces and black-box end-to-end tests against built binaries.
  - Conventional Commits and Semantic Versioning (`vMAJOR.MINOR.PATCH`), with universal (`arm64` + `x86_64`) macOS release binaries.

## Brand Commitments

- **Name**: `maanu-osx-toolbelt`
- **Icon**: Super minimalistic worker helmet (hard hat), used for both the macOS app icon (`.icns`) and the menu bar template icon.
- **Design language**: Native macOS design system.

## Evidence on Hand

- Existing CoreAudio reference implementation: `audio-defaults.swift`.
- No pre-existing app icon assets or UI screens; app icon and UI are greenfield.

## Product Principles

- **Native macOS restraint**: Follow macOS HIG and system materials so the app feels built into the OS.
- **Unobtrusive utility**: Stay quiet in the menu bar; act only on device connection and never fight manual user overrides.
- **Direct and minimal**: Prefer CoreAudio, SwiftUI, and AppKit directly over extra dependencies or abstractions.
- **Extensible toolbelt**: Keep the tabbed window architecture clean so future utilities slot in as new tabs.
