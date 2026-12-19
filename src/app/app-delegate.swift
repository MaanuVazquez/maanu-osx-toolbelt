import AppKit
import SwiftUI
import ToolbeltCore
import UserNotifications

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate, UNUserNotificationCenterDelegate {
    private let openSettingsOnLaunch: Bool
    private var statusItem: NSStatusItem?
    private var settingsWindow: NSWindow?
    private var state: ToolbeltAppState?

    init(openSettingsOnLaunch: Bool = false) {
        self.openSettingsOnLaunch = openSettingsOnLaunch
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        if Bundle.main.bundleURL.pathExtension == "app" {
            UNUserNotificationCenter.current().delegate = self
        }

        let appState = ToolbeltAppState()
        self.state = appState

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = HelmetIcon.menuBarImage(size: 18)
            button.imagePosition = .imageOnly
            button.toolTip = ToolbeltConstants.displayName
            button.setAccessibilityLabel(ToolbeltConstants.displayName)
        }

        let menu = NSMenu()
        menu.delegate = self
        menu.autoenablesItems = false
        item.menu = menu
        self.statusItem = item

        if openSettingsOnLaunch {
            openSettingsWindow()
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner]
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        state?.refreshLoginItem()
    }

    func applicationWillTerminate(_ notification: Notification) {
        state?.stopObserving()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettingsWindow()
        return true
    }

    func menuWillOpen(_ menu: NSMenu) {
        state?.refreshDevices()
        rebuildMenu(menu)
    }

    private func rebuildMenu(_ menu: NSMenu) {
        menu.removeAllItems()
        guard let state else { return }

        let autoSwitchItem = NSMenuItem(
            title: "Auto-Switch Audio",
            action: #selector(toggleAutoSwitch),
            keyEquivalent: ""
        )
        autoSwitchItem.target = self
        autoSwitchItem.state = state.settings.autoSwitchEnabled ? .on : .off
        menu.addItem(autoSwitchItem)

        let applyItem = NSMenuItem(
            title: "Apply Preferred Devices",
            action: #selector(applyPreferredDevices),
            keyEquivalent: ""
        )
        applyItem.target = self
        applyItem.isEnabled = state.canApplyNow
        menu.addItem(applyItem)

        menu.addItem(.separator())

        let inputSummary = deviceSummaryLine(
            label: "Input",
            preferred: state.settings.preferredInput,
            active: state.currentDefaultInput,
            connected: state.isConnected(state.settings.preferredInput, direction: .input)
        )
        let inputItem = NSMenuItem(title: inputSummary, action: nil, keyEquivalent: "")
        inputItem.isEnabled = false
        menu.addItem(inputItem)

        let outputSummary = deviceSummaryLine(
            label: "Output",
            preferred: state.settings.preferredOutput,
            active: state.currentDefaultOutput,
            connected: state.isConnected(state.settings.preferredOutput, direction: .output)
        )
        let outputItem = NSMenuItem(title: outputSummary, action: nil, keyEquivalent: "")
        outputItem.isEnabled = false
        menu.addItem(outputItem)

        menu.addItem(.separator())

        let settingsItem = NSMenuItem(
            title: "Settings…",
            action: #selector(openSettingsWindow),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit \(ToolbeltConstants.displayName)",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
    }

    private func deviceSummaryLine(
        label: String,
        preferred: String,
        active: String?,
        connected: Bool
    ) -> String {
        if !preferred.isEmpty {
            let suffix = connected ? "" : " (offline)"
            return "\(label): \(preferred)\(suffix)"
        }
        if let active, !active.isEmpty {
            return "\(label): \(active)"
        }
        return "\(label): None"
    }

    @objc private func toggleAutoSwitch() {
        guard let state else { return }
        state.setAutoSwitchEnabled(!state.settings.autoSwitchEnabled)
    }

    @objc private func applyPreferredDevices() {
        state?.applyNow()
    }

    @objc func openSettingsWindow() {
        guard let state else { return }
        state.refreshDevices()

        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let rootView = MainWindowView(state: state)
        let hostingController = NSHostingController(rootView: rootView)

        let window = NSWindow(contentViewController: hostingController)
        window.title = ToolbeltConstants.displayName
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.isReleasedWhenClosed = false
        window.center()
        window.setFrameAutosaveName("ToolbeltSettingsWindow")

        self.settingsWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
