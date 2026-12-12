import SwiftData

/// SwiftData models owned by the Reading feature.
enum ReadingModels {
    static var all: [any PersistentModel.Type] { [ReadingPlanRecord.self, CachedNIVChapter.self] }
}
