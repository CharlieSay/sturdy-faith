import FaithModels
import Foundation
import OSLog
import PracticeGate
import Scripture
import SwiftData

/// Loads today's stored questions, or builds and stores them once.
@MainActor
enum TodaysQuestions {
    private static let log = Logger(subsystem: "com.charliesay.faith", category: "questions")

    enum Failure: Error {
        case unknownDay
        case passageUnavailable
    }

    static func stored(in record: PracticeRecord) -> [Question]? {
        guard let data = record.questionsData,
              let questions = try? JSONDecoder().decode([Question].self, from: data),
              !questions.isEmpty,
              questions.allSatisfy({ $0.choices.indices.contains($0.correctIndex) })
        else { return nil }
        return questions
    }

    /// Stored questions if they still fit the day's passage; otherwise generates (or builds cloze)
    /// and stores them. Passed questions are always kept: by then the passage is pinned for the day.
    static func load(for record: PracticeRecord, context: ModelContext) async throws(Failure) -> [Question] {
        if record.questionsPassedAt != nil, let stored = stored(in: record) { return stored }
        guard let day = RecordDay.parse(record.dayID) else { throw .unknownDay }
        let reference: PassageReference
        let bsb: Passage
        do {
            reference = try TodaysPassage.reference(for: day, context: context)
            bsb = try BSB.chapter(reference)
        } catch {
            throw .passageUnavailable
        }
        if let stored = stored(in: record, for: reference) { return stored }
        let questions = await QuestionGenerator.questions(for: bsb, day: day)
        // Another load may have stored questions while this one was waiting on the model.
        if let stored = stored(in: record, for: reference) { return stored }
        // Don't keep questions from a load the view abandoned; the next visit generates again.
        guard !Task.isCancelled, !questions.isEmpty else { return questions }
        store(questions, for: reference, in: record, context: context)
        return questions
    }

    /// Stored questions, only if they were built from `reference`.
    private static func stored(in record: PracticeRecord, for reference: PassageReference) -> [Question]? {
        guard record.questionsReference == reference.description else { return nil }
        return stored(in: record)
    }

    private static func store(
        _ questions: [Question],
        for reference: PassageReference,
        in record: PracticeRecord,
        context: ModelContext
    ) {
        do {
            record.questionsData = try JSONEncoder().encode(questions)
            record.questionsReference = reference.description
            try context.save()
        } catch {
            // Charlie can still answer; the next visit builds and stores them again.
            log.error("Couldn't store today's questions")
        }
    }
}

/// Turns a stored practice-day id ("yyyy-MM-dd") back into a PracticeDay.
enum RecordDay {
    static func parse(_ id: String) -> PracticeDay? {
        let parts = id.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        let day = PracticeDay(year: parts[0], month: parts[1], day: parts[2])
        return day.id == id ? day : nil
    }
}
