import SwiftData

/// SwiftData models owned by the Study feature.
enum StudyModels {
    static var all: [any PersistentModel.Type] { [LessonTick.self, StudySessionRecord.self] }
}
