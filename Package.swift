// swift-tools-version: 6.0
import PackageDescription

// The rules, without Apple's Screen Time frameworks, so that they can be tested on a Mac: `swift test`.
let package = Package(
    name: "JustAPhoneCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(name: "JustAPhoneCore", path: "Core"),
        .testTarget(name: "JustAPhoneTests", dependencies: ["JustAPhoneCore"], path: "Tests"),
    ]
)
