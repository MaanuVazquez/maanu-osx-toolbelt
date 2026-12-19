import AppKit
import Foundation
import ToolbeltCore

private func generateIconset(at directoryPath: String) -> Int32 {
    let dirURL = URL(fileURLWithPath: directoryPath, isDirectory: true)
    do {
        try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
    } catch {
        FileHandle.standardError.write(
            Data("Failed to create directory \(directoryPath): \(error.localizedDescription)\n".utf8)
        )
        return 1
    }

    let entries: [(String, Int)] = [
        ("icon_16x16.png", 16),
        ("icon_16x16@2x.png", 32),
        ("icon_32x32.png", 32),
        ("icon_32x32@2x.png", 64),
        ("icon_128x128.png", 128),
        ("icon_128x128@2x.png", 256),
        ("icon_256x256.png", 256),
        ("icon_256x256@2x.png", 512),
        ("icon_512x512.png", 512),
        ("icon_512x512@2x.png", 1024),
    ]

    for (filename, size) in entries {
        guard let pngData = HelmetIcon.appIconPNGData(pixelSize: size) else {
            FileHandle.standardError.write(Data("Failed to render \(filename)\n".utf8))
            return 1
        }
        do {
            try pngData.write(to: dirURL.appendingPathComponent(filename), options: .atomic)
        } catch {
            FileHandle.standardError.write(
                Data("Failed to write \(filename): \(error.localizedDescription)\n".utf8)
            )
            return 1
        }
    }

    return 0
}

let args = Array(CommandLine.arguments.dropFirst())
var openSettingsOnLaunch = false

var index = 0
while index < args.count {
    let arg = args[index]
    switch arg {
    case "--version":
        print(ToolbeltConstants.appVersion)
        exit(0)
    case "--list-inputs":
        AudioHardware().listDevices(direction: .input).forEach { print($0) }
        exit(0)
    case "--list-outputs":
        AudioHardware().listDevices(direction: .output).forEach { print($0) }
        exit(0)
    case "--generate-icon":
        guard index + 1 < args.count else {
            FileHandle.standardError.write(Data("Missing output directory for --generate-icon\n".utf8))
            exit(1)
        }
        exit(generateIconset(at: args[index + 1]))
    case "--open-settings":
        openSettingsOnLaunch = true
    default:
        if arg.hasPrefix("-psn_") {
            // macOS LaunchServices process serial number argument; ignore.
            break
        }
        FileHandle.standardError.write(Data("Unknown argument: \(arg)\n".utf8))
        exit(1)
    }
    index += 1
}

let shouldOpenSettings = openSettingsOnLaunch
MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate(openSettingsOnLaunch: shouldOpenSettings)
    app.delegate = delegate
    withExtendedLifetime(delegate) {
        app.run()
    }
}
