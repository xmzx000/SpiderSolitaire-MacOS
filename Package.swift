// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SpiderSolitaire",
    platforms: [.macOS(.v12)],
    products: [
        .executable(name: "SpiderSolitaire", targets: ["SpiderSolitaire"])
    ],
    targets: [
        .executableTarget(name: "SpiderSolitaire"),
        .testTarget(name: "SpiderSolitaireTests", dependencies: ["SpiderSolitaire"])
    ]
)
