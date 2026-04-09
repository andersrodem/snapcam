// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SnapCam",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "SnapCam",
            path: "Sources/SnapCam",
            linkerSettings: [
                .linkedFramework("Carbon"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreMedia"),
            ]
        )
    ]
)
