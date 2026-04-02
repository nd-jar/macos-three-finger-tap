// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ThreeFingerTap",
    platforms: [.macOS(.v13)],
    targets: [
        .target(
            name: "ThreeFingerTapLib",
            path: "Sources/ThreeFingerTap",
            exclude: ["main.swift"],
            linkerSettings: [
                .unsafeFlags(["-F", "/System/Library/PrivateFrameworks"]),
                .linkedFramework("MultitouchSupport"),
            ]
        ),
        .executableTarget(
            name: "ThreeFingerTap",
            dependencies: ["ThreeFingerTapLib"],
            path: "Sources/ThreeFingerTapMain",
            linkerSettings: [
                .unsafeFlags(["-F", "/System/Library/PrivateFrameworks"]),
                .linkedFramework("MultitouchSupport"),
            ]
        ),
        .executableTarget(
            name: "ThreeFingerTapTests",
            dependencies: ["ThreeFingerTapLib"],
            path: "Tests/ThreeFingerTapTests",
            linkerSettings: [
                .unsafeFlags(["-F", "/System/Library/PrivateFrameworks"]),
                .linkedFramework("MultitouchSupport"),
            ]
        )
    ]
)
