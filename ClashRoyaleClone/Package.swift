// swift-tools-version:5.9
// NOTE: This Package.swift is for reference only.
// Open ClashRoyaleClone.xcodeproj in Xcode to build for iOS.
// SpriteKit requires an actual Xcode iOS target.

import PackageDescription

let package = Package(
    name: "ClashRoyaleClone",
    platforms: [.iOS(.v16)],
    targets: [
        .target(
            name: "ClashRoyaleClone",
            path: "Sources/Game",
            resources: [.copy("../../Resources")]
        )
    ]
)
