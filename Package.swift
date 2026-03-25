// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CameraDemo",
    platforms: [
        .macOS(.v14),
        .iOS(.v17),
    ],
    products: [
        .executable(name: "CameraDemo", targets: ["CameraDemo"]),
        .executable(name: "JuliaPhone", targets: ["JuliaPhone"]),
    ],
    dependencies: [
        // No external dependencies
    ],
    targets: [
        .target(
            name: "JuliaKit",
            path: "Sources/JuliaKit",
            exclude: [
                "Filters/JuliaWarp.ci.metal",
                "Filters/ChromaticAberration.ci.metal",
            ],
            resources: [
                .copy("Filters/JuliaWarp.ci.metallib"),
                .copy("Filters/ChromaticAberration.ci.metallib"),
            ],
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreImage"),
                .linkedFramework("Cocoa", .when(platforms: [.macOS])),
                .linkedFramework("UIKit", .when(platforms: [.iOS])),
            ]
        ),
        .executableTarget(
            name: "CameraDemo",
            dependencies: ["JuliaKit"],
            path: "Sources/CameraDemo",
            swiftSettings: [
                .define("ENABLE_AVFOUNDATION")
            ],
            linkerSettings: [
                .linkedFramework("SwiftUI"),
                .linkedFramework("Cocoa", .when(platforms: [.macOS])),
                .linkedFramework("UIKit", .when(platforms: [.iOS])),
            ]
        ),
        .executableTarget(
            name: "JuliaPhone",
            dependencies: ["JuliaKit"],
            path: "Sources/JuliaPhone",
            exclude: ["Info.plist"],
            swiftSettings: [
                .define("ENABLE_AVFOUNDATION")
            ],
            linkerSettings: [
                .linkedFramework("SwiftUI"),
                .linkedFramework("UIKit", .when(platforms: [.iOS])),
                .linkedFramework("AVKit"),
            ]
        ),
        .testTarget(
            name: "JuliaKitTests",
            dependencies: ["JuliaKit"],
            path: "Tests/JuliaKitTests",
            linkerSettings: [
                .linkedFramework("CoreImage"),
            ]
        ),
    ]
)
