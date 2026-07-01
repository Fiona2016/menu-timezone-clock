// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "MenuTimeZoneClock",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "TimeZoneMenuBarCore",
            targets: ["TimeZoneMenuBarCore"]
        ),
        .executable(
            name: "MenuTimeZoneClock",
            targets: ["TimeZoneMenuBarApp"]
        )
    ],
    targets: [
        .target(name: "TimeZoneMenuBarCore"),
        .executableTarget(
            name: "TimeZoneMenuBarApp",
            dependencies: ["TimeZoneMenuBarCore"]
        ),
        .testTarget(
            name: "TimeZoneMenuBarCoreTests",
            dependencies: ["TimeZoneMenuBarCore"]
        )
    ]
)
