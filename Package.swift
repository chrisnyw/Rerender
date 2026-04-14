// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Rerender",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "Rerender", targets: ["Rerender"]),
    ],
    targets: [
        .target(name: "Rerender"),
        .testTarget(
            name: "RerenderTests",
            dependencies: ["Rerender"]
        ),
    ]
)
