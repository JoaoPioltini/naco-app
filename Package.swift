// swift-tools-version: 5.9
import PackageDescription

// Pure app logic can be verified without a simulator or microphone.
let package = Package(
    name: "NacoCore",
    platforms: [.macOS(.v13)],
    products: [.library(name: "NacoCore", targets: ["NacoCore"])],
    targets: [
        .target(name: "NacoCore", path: "chefe/chefe", exclude: [
            "Views", "ViewModel", "Services", "Assets.xcassets", "chefeApp.swift",
            "jsonformatter.json", "AppIcon.jpg", "Models/Imagens", "Models/Audios"
        ], sources: ["Domain", "Models"]),
        .testTarget(name: "NacoCoreTests", dependencies: ["NacoCore"], path: "Tests/NacoCoreTests")
    ]
)
