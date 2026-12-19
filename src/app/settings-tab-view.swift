import SwiftUI
import ToolbeltCore

struct SettingsTabView: View {
    @ObservedObject var state: ToolbeltAppState

    var body: some View {
        Form {
            Section {
                Toggle(
                    "Start at login",
                    isOn: Binding(
                        get: { state.settings.launchAtLogin },
                        set: { state.setLaunchAtLogin($0) }
                    )
                )

                if state.loginItemRequiresApproval {
                    Button("Approve in System Settings…") { state.openLoginItemSettings() }
                }

                if let error = state.loginItemError {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } header: {
                Text("General")
            } footer: {
                Text("Launch maanu-osx-toolbelt in the menu bar when you sign in.")
            }

            Section {
                Toggle(
                    "Auto-switch audio devices",
                    isOn: Binding(
                        get: { state.settings.autoSwitchEnabled },
                        set: { state.setAutoSwitchEnabled($0) }
                    )
                )

                deviceRow("Preferred input", direction: .input, active: state.currentDefaultInput)
                deviceRow("Preferred output", direction: .output, active: state.currentDefaultOutput)

                Toggle(
                    "Pin volume to 100%",
                    isOn: Binding(
                        get: { state.settings.pinVolumeToMax },
                        set: { state.setPinVolumeToMax($0) }
                    )
                )

                Toggle(
                    "Show switch notifications",
                    isOn: Binding(
                        get: { state.settings.notificationsEnabled },
                        set: { state.setNotificationsEnabled($0) }
                    )
                )

                if let error = state.settingsError {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                HStack(spacing: 12) {
                    Text(state.lastStatusMessage ?? "Switches at startup and when a preferred device connects.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Button("Apply Now") {
                        state.applyNow()
                    }
                    .disabled(!state.canApplyNow)
                }
            } header: {
                Text("Audio Auto-Switch")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
    }

    private func deviceRow(_ title: String, direction: AudioDirection, active: String?) -> some View {
        LabeledContent {
            Picker(title, selection: Binding(
                get: { state.settings.preferredDevice(for: direction) },
                set: { state.setPreferredDevice($0, direction: direction) }
            )) {
                Text("None").tag("")
                ForEach(state.pickerDevices(for: direction), id: \.self) { name in
                    Text(deviceLabel(name, direction: direction)).tag(name)
                }
            }
            .labelsHidden()
            .frame(width: 172, alignment: .trailing)
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                if let active {
                    Text("Active: \(active)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .help(active)
                }
            }
        }
    }

    private func deviceLabel(_ name: String, direction: AudioDirection) -> String {
        if state.isConnected(name, direction: direction) {
            return name
        }
        return "\(name) (Not connected)"
    }
}
