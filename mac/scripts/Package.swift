// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "KeyputMethoardScripts",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "move-mouse-to-last-screen", targets: ["LastScreen"]),
        .executable(name: "move-mouse-to-next-screen", targets: ["NextScreen"]),
        .executable(name: "move-app", targets: ["MoveApp"]),
    ],
    targets: [
        .target(name: "Utils"),
        .executableTarget(name: "MoveApp", dependencies: ["Utils"]),
        .executableTarget(name: "LastScreen", dependencies: ["Utils"]),
        .executableTarget(name: "NextScreen", dependencies: ["Utils"]),
    ],
    swiftLanguageModes: [.v5]
)
