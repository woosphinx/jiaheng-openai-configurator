// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "JiaHongConfigurator",
    platforms: [
        .macOS(.v11)
    ],
    products: [
        .executable(name: "JiaHongConfigurator", targets: ["JiaHongConfigurator"])
    ],
    targets: [
        .executableTarget(
            name: "JiaHongConfigurator",
            path: "Sources"
        )
    ]
)
