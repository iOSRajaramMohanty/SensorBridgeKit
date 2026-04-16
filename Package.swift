// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SensorBridgeKit",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "SensorBridgeKit",
            targets: ["SensorBridgeKit"]
        )
    ],
    targets: [
        // Objective-C (ARC-managed) ring buffer / parser utilities.
        .target(
            name: "ObjCInterop",
            path: "Sources/ObjCInterop",
            publicHeadersPath: "include"
        ),

        // Swift SDK entrypoint.
        .target(
            name: "SensorBridgeKit",
            dependencies: ["ObjCInterop"],
            path: "Sources/SensorBridgeKit"
        ),

        // Sample iOS app (open the package in Xcode and run this target).
        .executableTarget(
            name: "SensorBridgeExample",
            dependencies: ["SensorBridgeKit"],
            path: "Sources/SensorBridgeExample"
        ),

        .testTarget(
            name: "SensorBridgeKitTests",
            dependencies: ["SensorBridgeKit"],
            path: "Tests/SensorBridgeKitTests"
        )
    ]
)

