#if DEBUG
import Observation
import PrayerTiming
import SwiftUI

// DEBUG builds only. Never compiled into release.
// Shows what the voice detector hears, so Charlie can check on the iPhone which labels praying
// in tongues produces. In memory and on screen only: not persisted, not logged, not sent.

/// One classifier decision: top labels and whether it counted as voice.
struct ClassifierSnapshot: Sendable {
    let top: [LabelScore]
    let voiced: Bool
    let detector: VoiceDetector
}

@MainActor
@Observable
final class ClassifierDebugLog {
    struct Entry: Identifiable {
        let id: Int
        let snapshot: ClassifierSnapshot
    }

    static let capacity = 20

    private(set) var entries: [Entry] = []
    private var nextID = 0

    func append(_ snapshot: ClassifierSnapshot) {
        let entry = Entry(id: nextID, snapshot: snapshot)
        nextID += 1
        entries = Array(([entry] + entries).prefix(Self.capacity))
    }
}

struct ClassifierDebugList: View {
    let log: ClassifierDebugLog

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("DEBUG · what the detector hears")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    ForEach(log.entries) { entry in
                        Text(Self.line(for: entry.snapshot))
                            .font(.caption2.monospaced())
                            .foregroundStyle(entry.snapshot.voiced ? .primary : .secondary)
                    }
                }
            }
            .frame(maxHeight: 120)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private static func line(for snapshot: ClassifierSnapshot) -> String {
        let mark = snapshot.voiced ? "V" : "-"
        let source = snapshot.detector == .classifier ? "" : "[energy] "
        let labels = snapshot.top
            .map { "\($0.label) \(String(format: "%.2f", $0.confidence))" }
            .joined(separator: "  ")
        return "\(mark) \(source)\(labels)"
    }
}
#endif
