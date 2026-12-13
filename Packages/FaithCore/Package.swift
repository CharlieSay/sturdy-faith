// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "FaithCore",
    platforms: [.iOS("27.0"), .macOS("27.0")],
    products: [
        .library(
            name: "FaithCore",
            targets: ["FaithModels", "DayPolicy", "PrayerTiming", "Scripture"]
        ),
    ],
    targets: [
        // Shared value types: practice day, passages. No logic beyond calendar maths.
        .target(name: "FaithModels"),
        // Pure: what is blocked when. Owns every schedule rule.
        .target(name: "DayPolicy", dependencies: ["FaithModels"]),
        .target(name: "PrayerTiming"),
        // Bundled BSB, reading plan, passage loading.
        .target(name: "Scripture", dependencies: ["FaithModels"], resources: [.copy("Resources/BSB"), .copy("Resources/BSB-NOTICE.md")]),

        .testTarget(name: "FaithModelsTests", dependencies: ["FaithModels"]),
        .testTarget(name: "DayPolicyTests", dependencies: ["DayPolicy"]),
        .testTarget(name: "PrayerTimingTests", dependencies: ["PrayerTiming"]),
        .testTarget(name: "ScriptureTests", dependencies: ["Scripture"]),
    ]
)
