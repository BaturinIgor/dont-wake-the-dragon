// swift-tools-version:5.9
// HoardCore: rules, simulation, solver and level pack of «Don't Wake the Dragon!».
// Pure Swift + Foundation, no UI: `swift test` runs on any Mac (and on Linux).
import PackageDescription

let package = Package(
    name: "HoardCore",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [.library(name: "HoardCore", targets: ["HoardCore"])],
    targets: [
        .target(name: "HoardCore", resources: [.process("Resources")]),
        .testTarget(name: "HoardCoreTests", dependencies: ["HoardCore"], resources: [.process("Resources")]),
    ]
)
