// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WorkBuddyConfigurator",
    platforms: [
        .macOS(.v11)
    ],
    products: [
        .executable(name: "WorkBuddyConfigurator", targets: ["WorkBuddyConfigurator"])
    ],
    targets: [
        .executableTarget(
            name: "WorkBuddyConfigurator",
            path: "Sources"
        )
    ]
)
