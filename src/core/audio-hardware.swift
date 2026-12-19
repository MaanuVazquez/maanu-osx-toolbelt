import CoreAudio
import Foundation

public struct AudioHardware: Sendable {
    public init() {}

    public func allDeviceIDs() -> [AudioDeviceID] {
        var addr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(
            AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size
        ) == noErr, size > 0 else {
            return []
        }

        var ids = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
        guard AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size, &ids
        ) == noErr else {
            return []
        }
        return ids
    }

    public func deviceName(_ deviceID: AudioDeviceID) -> String? {
        var addr = AudioObjectPropertyAddress(
            mSelector: kAudioObjectPropertyName,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var name: Unmanaged<CFString>? = nil
        var size = UInt32(MemoryLayout<Unmanaged<CFString>>.size)
        guard AudioObjectGetPropertyData(deviceID, &addr, 0, nil, &size, &name) == noErr else {
            return nil
        }
        return name?.takeRetainedValue() as String?
    }

    public func hasChannels(_ deviceID: AudioDeviceID, direction: AudioDirection) -> Bool {
        let scope: AudioObjectPropertyScope =
            direction == .input ? kAudioDevicePropertyScopeInput : kAudioDevicePropertyScopeOutput
        var addr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyStreamConfiguration,
            mScope: scope,
            mElement: kAudioObjectPropertyElementMain
        )
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(deviceID, &addr, 0, nil, &size) == noErr, size > 0 else {
            return false
        }
        let buf = UnsafeMutableRawPointer.allocate(
            byteCount: Int(size),
            alignment: MemoryLayout<AudioBufferList>.alignment
        )
        defer { buf.deallocate() }
        guard AudioObjectGetPropertyData(deviceID, &addr, 0, nil, &size, buf) == noErr else {
            return false
        }
        return buf.load(as: AudioBufferList.self).mNumberBuffers > 0
    }

    public func listDevices(direction: AudioDirection) -> [String] {
        var seen: Set<String> = []
        var result: [String] = []
        for id in allDeviceIDs() {
            guard hasChannels(id, direction: direction), let name = deviceName(id) else {
                continue
            }
            if seen.insert(name).inserted {
                result.append(name)
            }
        }
        return result
    }

    public func snapshot() -> AudioDeviceSnapshot {
        AudioDeviceSnapshot(
            inputs: Set(listDevices(direction: .input)),
            outputs: Set(listDevices(direction: .output))
        )
    }

    public func currentDefaultDeviceName(direction: AudioDirection) -> String? {
        let selector: AudioObjectPropertySelector =
            direction == .input
            ? kAudioHardwarePropertyDefaultInputDevice
            : kAudioHardwarePropertyDefaultOutputDevice
        var addr = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var deviceID = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        guard AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size, &deviceID
        ) == noErr else {
            return nil
        }
        return deviceName(deviceID)
    }

    public func findDevice(named name: String, direction: AudioDirection) -> AudioDeviceID? {
        allDeviceIDs().first { deviceName($0) == name && hasChannels($0, direction: direction) }
    }

    @discardableResult
    public func setDefault(_ deviceID: AudioDeviceID, direction: AudioDirection) -> Bool {
        let selector: AudioObjectPropertySelector =
            direction == .input
            ? kAudioHardwarePropertyDefaultInputDevice
            : kAudioHardwarePropertyDefaultOutputDevice
        var addr = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var id = deviceID
        return AudioObjectSetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &addr,
            0,
            nil,
            UInt32(MemoryLayout<AudioDeviceID>.size),
            &id
        ) == noErr
    }

    @discardableResult
    public func setVolumeMax(_ deviceID: AudioDeviceID, direction: AudioDirection) -> Bool {
        let scope: AudioObjectPropertyScope =
            direction == .input ? kAudioDevicePropertyScopeInput : kAudioDevicePropertyScopeOutput
        var volume = ToolbeltConstants.maxVolumeScalar
        var didSet = false

        for element in UInt32(0)...ToolbeltConstants.maxVolumeElementIndex {
            var addr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyVolumeScalar,
                mScope: scope,
                mElement: element
            )
            guard AudioObjectHasProperty(deviceID, &addr) else { continue }
            var settable: DarwinBoolean = false
            guard AudioObjectIsPropertySettable(deviceID, &addr, &settable) == noErr,
                  settable.boolValue else {
                continue
            }
            if AudioObjectSetPropertyData(
                deviceID, &addr, 0, nil, UInt32(MemoryLayout<Float32>.size), &volume
            ) == noErr {
                didSet = true
            }
        }
        return didSet
    }

    @discardableResult
    public func apply(_ action: AudioSwitchAction) -> Bool {
        guard let id = findDevice(named: action.deviceName, direction: action.direction) else {
            return false
        }
        let switched = setDefault(id, direction: action.direction)
        if switched && action.pinVolumeToMax {
            setVolumeMax(id, direction: action.direction)
        }
        return switched
    }
}

public final class AudioHardwareObserver {
    private var listeners: [(AudioObjectPropertyAddress, AudioObjectPropertyListenerBlock)] = []

    public init() {}

    public func start(
        onDevicesChanged: @escaping @Sendable () -> Void,
        onDefaultsChanged: @escaping @Sendable () -> Void
    ) {
        stop()

        let devicesAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let defaultInputAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultInputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let defaultOutputAddr = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        addListener(address: devicesAddr, handler: onDevicesChanged)
        addListener(address: defaultInputAddr, handler: onDefaultsChanged)
        addListener(address: defaultOutputAddr, handler: onDefaultsChanged)
    }

    public func stop() {
        for (address, block) in listeners {
            var mutableAddr = address
            AudioObjectRemovePropertyListenerBlock(
                AudioObjectID(kAudioObjectSystemObject),
                &mutableAddr,
                DispatchQueue.main,
                block
            )
        }
        listeners.removeAll()
    }

    deinit {
        stop()
    }

    private func addListener(
        address: AudioObjectPropertyAddress,
        handler: @escaping @Sendable () -> Void
    ) {
        var mutableAddr = address
        let block: AudioObjectPropertyListenerBlock = { _, _ in
            handler()
        }
        let status = AudioObjectAddPropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject),
            &mutableAddr,
            DispatchQueue.main,
            block
        )
        if status == noErr {
            listeners.append((address, block))
        }
    }
}
