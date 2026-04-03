// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "Vile",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(name: "Vile", targets: ["Vile"])
    ],
    targets: [
        .executableTarget(
            name: "Vile",
            dependencies: [],
            path: "Sources/Vile"
        )
    ]
)
