// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MacMirror",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "MacMirror",
            path: "Sources"
        )
    ]
)
