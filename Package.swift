// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "Tanime",
    platforms: [.macOS(.v10_15)],
    products: [
        .library(name: "TanimeCore", targets: ["TanimeCore"]),
        .executable(name: "TanimeApp", targets: ["TanimeApp"])
    ],
    targets: [
        .target(name: "TanimeCore"),
        .target(name: "TanimeApp", dependencies: ["TanimeCore"]),
        .testTarget(name: "TanimeCoreTests", dependencies: ["TanimeCore"])
    ]
)
