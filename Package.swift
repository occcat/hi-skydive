// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "HiSkydive",
    platforms: [.macOS(.v26)],
    products: [.executable(name: "hi-skydive", targets: ["HiSkydive"])],
    targets: [
        .target(name: "WakeCore"),
        .executableTarget(name: "HiSkydive", dependencies: ["WakeCore"]),
        .testTarget(name: "HiSkydiveTests", dependencies: ["HiSkydive"]),
        .testTarget(name: "WakeCoreTests", dependencies: ["WakeCore"])
    ],
    swiftLanguageModes: [.v5]
)
