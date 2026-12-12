import SwiftData

/// Every SwiftData model in the app. Each feature lists its own models in its folder.
enum AppSchema {
    static var models: [any PersistentModel.Type] {
        [PracticeRecord.self] + ReadingModels.all + StudyModels.all + PrayerModels.all
    }

    /// Store lives in the app's default container for now.
    /// Ticket 10 moves it into the App Group (extensions must read enforcement state)
    /// and sets data-protection classes (spec "Storage").
    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(models)
        // Explicitly local: adding an iCloud capability later must never start syncing private models.
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, configurations: [config])
    }
}
