// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Rerender",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "Rerender", targets: ["Rerender"]),
        .executable(name: "RerenderDemo", targets: ["RerenderDemo"]),
    ],
    targets: [
        .target(name: "Rerender"),
        .executableTarget(
            name: "RerenderDemo",
            dependencies: ["Rerender"],
            path: "Demo"
        ),
        .testTarget(
            name: "RerenderTests",
            dependencies: ["Rerender"]
        ),
    ]
)
