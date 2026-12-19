import ToolbeltCore

@main
struct AudioSwitchCheck {
    static func main() {
        var engine = AudioSwitchEngine()
        let settings = AppSettings(preferredOutput: "USB DAC", pinVolumeToMax: false, notificationsEnabled: false)
        let connected = AudioDeviceSnapshot(outputs: ["USB DAC", "Speakers"])
        let disconnected = AudioDeviceSnapshot(outputs: ["Speakers"])
        let expected = [AudioSwitchAction(direction: .output, deviceName: "USB DAC", pinVolumeToMax: false, shouldNotify: false)]

        precondition(engine.evaluate(settings: settings, current: connected, initial: true) == expected, "Apply a connected preferred output at startup")
        precondition(engine.evaluate(settings: settings, current: connected, initial: false).isEmpty, "Do not override a manual change while the preferred output stays connected")
        precondition(engine.evaluate(settings: settings, current: disconnected, initial: false).isEmpty, "Do not apply an offline output")
        precondition(engine.evaluate(settings: settings, current: connected, initial: false) == expected, "Apply the preferred output when it reconnects")
    }
}
