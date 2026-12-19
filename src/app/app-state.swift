import Foundation
import SwiftUI
import ToolbeltCore
import UserNotifications

@MainActor
final class ToolbeltAppState: ObservableObject {
    @Published private(set) var settings: AppSettings
    @Published private(set) var inputDevices: [String] = []
    @Published private(set) var outputDevices: [String] = []
    @Published private(set) var currentDefaultInput: String?
    @Published private(set) var currentDefaultOutput: String?
    @Published private(set) var lastStatusMessage: String?
    @Published private(set) var loginItemError: String?
    @Published private(set) var settingsError: String?

    private let store: SettingsStore
    private let hardware: AudioHardware
    private let loginItems: LoginItemManager
    private let observer: AudioHardwareObserver
    private var engine: AudioSwitchEngine

    init(
        store: SettingsStore = SettingsStore(),
        hardware: AudioHardware = AudioHardware(),
        loginItems: LoginItemManager = LoginItemManager()
    ) {
        self.store = store
        self.hardware = hardware
        self.loginItems = loginItems
        self.observer = AudioHardwareObserver()
        self.engine = AudioSwitchEngine()

        var loaded = store.load()
        loaded.launchAtLogin = loginItems.isEnabled
        self.settings = loaded

        refreshDevices()
        evaluateDevices(initial: true)
        startObserving()
    }

    func startObserving() {
        observer.start(
            onDevicesChanged: { [weak self] in
                Task { @MainActor [weak self] in
                    self?.handleHardwareDevicesChanged()
                }
            },
            onDefaultsChanged: { [weak self] in
                Task { @MainActor [weak self] in
                    self?.refreshCurrentDefaults()
                }
            }
        )
    }

    func stopObserving() {
        observer.stop()
    }

    func refreshDevices() {
        inputDevices = hardware.listDevices(direction: .input)
        outputDevices = hardware.listDevices(direction: .output)
        currentDefaultInput = hardware.currentDefaultDeviceName(direction: .input)
        currentDefaultOutput = hardware.currentDefaultDeviceName(direction: .output)
    }

    func isConnected(_ deviceName: String, direction: AudioDirection) -> Bool {
        guard !deviceName.isEmpty else { return false }
        switch direction {
        case .input:
            return inputDevices.contains(deviceName)
        case .output:
            return outputDevices.contains(deviceName)
        }
    }

    func pickerDevices(for direction: AudioDirection) -> [String] {
        let connected = direction == .input ? inputDevices : outputDevices
        let preferred = settings.preferredDevice(for: direction)
        if !preferred.isEmpty && !connected.contains(preferred) {
            return connected + [preferred]
        }
        return connected
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        loginItemError = nil
        do {
            try loginItems.setEnabled(enabled)
            refreshLoginItem()
        } catch {
            refreshLoginItem()
            loginItemError = "Could not update launch at login: \(error.localizedDescription)"
        }
    }

    var loginItemRequiresApproval: Bool { loginItems.requiresApproval }

    func refreshLoginItem() {
        settings.launchAtLogin = loginItems.isEnabled
    }

    func openLoginItemSettings() {
        loginItems.openSystemSettings()
    }

    func setAutoSwitchEnabled(_ enabled: Bool) {
        settings.autoSwitchEnabled = enabled
        persistSettings()
    }

    func setPreferredDevice(_ name: String, direction: AudioDirection) {
        settings.setPreferredDevice(name, for: direction)
        persistSettings()
    }

    func setPinVolumeToMax(_ enabled: Bool) {
        settings.pinVolumeToMax = enabled
        persistSettings()
    }

    func setNotificationsEnabled(_ enabled: Bool) {
        settings.notificationsEnabled = enabled
        persistSettings()
    }

    func applyNow() {
        let snapshot = hardware.snapshot()
        let actions = AudioSwitchEngine.immediateActions(settings: settings, current: snapshot)
        guard !actions.isEmpty else {
            lastStatusMessage = "No preferred devices are connected."
            return
        }

        var appliedNames: [String] = []
        for action in actions {
            if apply(action) {
                appliedNames.append(action.deviceName)
            }
        }

        refreshDevices()
        if appliedNames.isEmpty {
            lastStatusMessage = "Could not switch audio devices."
        } else {
            lastStatusMessage = "Applied: \(appliedNames.joined(separator: ", "))"
        }
    }

    var canApplyNow: Bool {
        isConnected(settings.preferredInput, direction: .input)
            || isConnected(settings.preferredOutput, direction: .output)
    }

    private func handleHardwareDevicesChanged() {
        refreshDevices()
        evaluateDevices(initial: false)
    }

    private func refreshCurrentDefaults() {
        currentDefaultInput = hardware.currentDefaultDeviceName(direction: .input)
        currentDefaultOutput = hardware.currentDefaultDeviceName(direction: .output)
    }

    private func evaluateDevices(initial: Bool) {
        let snapshot = AudioDeviceSnapshot(
            inputs: Set(inputDevices),
            outputs: Set(outputDevices)
        )
        let actions = engine.evaluate(settings: settings, current: snapshot, initial: initial)
        for action in actions {
            _ = apply(action)
        }
        if !actions.isEmpty {
            refreshCurrentDefaults()
        }
    }

    private func apply(_ action: AudioSwitchAction) -> Bool {
        guard hardware.apply(action) else { return false }
        if action.shouldNotify, Bundle.main.bundleURL.pathExtension == "app" {
            Task {
                let center = UNUserNotificationCenter.current()
                guard (try? await center.requestAuthorization(options: [.alert])) == true else { return }
                let content = UNMutableNotificationContent()
                content.title = action.direction == .input ? "Audio input changed" : "Audio output changed"
                content.body = action.deviceName
                try? await center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
            }
        }
        return true
    }

    private func persistSettings() {
        do {
            try store.save(settings)
            settingsError = nil
        } catch {
            settingsError = "Could not save settings: \(error.localizedDescription)"
        }
    }
}
