// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "FaithCore",
    platforms: [.iOS("27.0"), .macOS("27.0")],
    products: [
        .library(
            name: "FaithCore",
            targets: ["FaithModels", "DayPolicy", "PracticeGate", "PrayerTiming", "Scripture", "Study"]
        ),
    ],
    targets: [
        // Shared value types: practice day, passages, questions. No logic beyond calendar maths.
        .target(name: "FaithModels"),
        // Pure: what is blocked when. Owns every schedule rule.
        .target(name: "DayPolicy", dependencies: ["FaithModels"]),
        // Pure: does today's practice pass. Cloze questions live here too.
        .target(name: "PracticeGate", dependencies: ["FaithModels"]),
        // Pure: prayer step state, wall-clock timer and voiced-seconds counting. The 5-minute rule
        // itself stays in PracticeGate.
        .target(name: "PrayerTiming", dependencies: ["PracticeGate"]),
        // Bundled BSB, reading plan, passage loading.
        .target(name: "Scripture", dependencies: ["FaithModels"], resources: [.copy("Resources/BSB"), .copy("Resources/BSB-NOTICE.md")]),
        // TheosU course, lessons, slots, recall fallback.
        .target(name: "Study", dependencies: ["FaithModels"]),

        .testTarget(name: "FaithModelsTests", dependencies: ["FaithModels"]),
        .testTarget(name: "DayPolicyTests", dependencies: ["DayPolicy"]),
        .testTarget(name: "PracticeGateTests", dependencies: ["PracticeGate"]),
        .testTarget(name: "PrayerTimingTests", dependencies: ["PrayerTiming"]),
        .testTarget(name: "ScriptureTests", dependencies: ["Scripture"]),
        .testTarget(name: "StudyTests", dependencies: ["Study"]),
    ]
)
