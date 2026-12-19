// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "maanu-osx-toolbelt",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "ToolbeltCore",
            targets: ["ToolbeltCore"]
        ),
        .executable(
            name: "maanu-osx-toolbelt",
            targets: ["MaanuOsxToolbelt"]
        ),
    ],
    targets: [
        .target(
            name: "ToolbeltCore",
            path: "src/core",
            linkerSettings: [
                .linkedFramework("CoreAudio"),
                .linkedFramework("AppKit"),
            ]
        ),
        .executableTarget(
            name: "MaanuOsxToolbelt",
            dependencies: ["ToolbeltCore"],
            path: "src/app",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("CoreAudio"),
            ]
        ),
        .executableTarget(
            name: "audio-switch-check",
            dependencies: ["ToolbeltCore"],
            path: "tests/unit"
        ),
    ]
)
