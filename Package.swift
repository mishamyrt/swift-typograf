// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Typograf",
    platforms: [
        .macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1)
    ],
    products: [.library(name: "Typograf", targets: ["Typograf"])],
    targets: [
        .target(name: "Typograf"),
        .testTarget(name: "TypografTests", dependencies: ["Typograf"])
    ]
)
