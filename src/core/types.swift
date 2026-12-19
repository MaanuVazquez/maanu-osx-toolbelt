import Foundation

public enum AudioDirection: String, Codable, Sendable, CaseIterable {
    case input
    case output
}

public struct AppSettings: Codable, Equatable, Sendable {
    public var launchAtLogin: Bool
    public var autoSwitchEnabled: Bool
    public var preferredInput: String
    public var preferredOutput: String
    public var pinVolumeToMax: Bool
    public var notificationsEnabled: Bool

    public init(
        launchAtLogin: Bool = false,
        autoSwitchEnabled: Bool = true,
        preferredInput: String = "",
        preferredOutput: String = "",
        pinVolumeToMax: Bool = true,
        notificationsEnabled: Bool = true
    ) {
        self.launchAtLogin = launchAtLogin
        self.autoSwitchEnabled = autoSwitchEnabled
        self.preferredInput = preferredInput
        self.preferredOutput = preferredOutput
        self.pinVolumeToMax = pinVolumeToMax
        self.notificationsEnabled = notificationsEnabled
    }

    public func preferredDevice(for direction: AudioDirection) -> String {
        switch direction {
        case .input: return preferredInput
        case .output: return preferredOutput
        }
    }

    public mutating func setPreferredDevice(_ name: String, for direction: AudioDirection) {
        switch direction {
        case .input: preferredInput = name
        case .output: preferredOutput = name
        }
    }
}

public struct AudioDeviceSnapshot: Equatable, Sendable {
    public let inputs: Set<String>
    public let outputs: Set<String>

    public init(inputs: Set<String> = [], outputs: Set<String> = []) {
        self.inputs = inputs
        self.outputs = outputs
    }
}

public struct AudioSwitchAction: Equatable, Sendable {
    public let direction: AudioDirection
    public let deviceName: String
    public let pinVolumeToMax: Bool
    public let shouldNotify: Bool

    public init(
        direction: AudioDirection,
        deviceName: String,
        pinVolumeToMax: Bool,
        shouldNotify: Bool
    ) {
        self.direction = direction
        self.deviceName = deviceName
        self.pinVolumeToMax = pinVolumeToMax
        self.shouldNotify = shouldNotify
    }
}

public struct AudioSwitchEngine: Sendable {
    public private(set) var previousSnapshot: AudioDeviceSnapshot

    public init(previousSnapshot: AudioDeviceSnapshot = AudioDeviceSnapshot()) {
        self.previousSnapshot = previousSnapshot
    }

    /// Computes switch actions for newly connected preferred devices (or already-connected
    /// devices when `initial` is true). Always updates the tracked snapshot so toggling
    /// auto-switch off and back on does not misclassify already-connected devices.
    public mutating func evaluate(
        settings: AppSettings,
        current: AudioDeviceSnapshot,
        initial: Bool
    ) -> [AudioSwitchAction] {
        defer { previousSnapshot = current }

        guard settings.autoSwitchEnabled else { return [] }

        let addedInputs = initial ? current.inputs : current.inputs.subtracting(previousSnapshot.inputs)
        let addedOutputs = initial ? current.outputs : current.outputs.subtracting(previousSnapshot.outputs)

        var actions: [AudioSwitchAction] = []

        if !settings.preferredInput.isEmpty && addedInputs.contains(settings.preferredInput) {
            actions.append(
                AudioSwitchAction(
                    direction: .input,
                    deviceName: settings.preferredInput,
                    pinVolumeToMax: settings.pinVolumeToMax,
                    shouldNotify: settings.notificationsEnabled
                )
            )
        }

        if !settings.preferredOutput.isEmpty && addedOutputs.contains(settings.preferredOutput) {
            actions.append(
                AudioSwitchAction(
                    direction: .output,
                    deviceName: settings.preferredOutput,
                    pinVolumeToMax: settings.pinVolumeToMax,
                    shouldNotify: settings.notificationsEnabled
                )
            )
        }

        return actions
    }

    /// Computes explicit "Apply Now" actions for whichever preferred devices are currently connected.
    public static func immediateActions(
        settings: AppSettings,
        current: AudioDeviceSnapshot
    ) -> [AudioSwitchAction] {
        var actions: [AudioSwitchAction] = []

        if !settings.preferredInput.isEmpty && current.inputs.contains(settings.preferredInput) {
            actions.append(
                AudioSwitchAction(
                    direction: .input,
                    deviceName: settings.preferredInput,
                    pinVolumeToMax: settings.pinVolumeToMax,
                    shouldNotify: settings.notificationsEnabled
                )
            )
        }

        if !settings.preferredOutput.isEmpty && current.outputs.contains(settings.preferredOutput) {
            actions.append(
                AudioSwitchAction(
                    direction: .output,
                    deviceName: settings.preferredOutput,
                    pinVolumeToMax: settings.pinVolumeToMax,
                    shouldNotify: settings.notificationsEnabled
                )
            )
        }

        return actions
    }
}
