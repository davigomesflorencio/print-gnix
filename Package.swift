// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PrintMac",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "PrintMac", resources: [.process("Resources")])
    ]
)
