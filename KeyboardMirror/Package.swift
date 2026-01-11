// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KeyboardMirror",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "KeyboardMirror", targets: ["KeyboardMirror"])
    ],
    targets: [
        .executableTarget(
            name: "KeyboardMirror",
            path: "Sources",
            resources: [
                .process("../Resources")
            ]
        )
    ]
)
